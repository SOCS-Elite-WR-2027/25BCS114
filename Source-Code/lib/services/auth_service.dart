import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/app_user.dart';
import 'db_service.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _sessionKey = 'current_user_id_v1';

  final _dbService = DbService.instance;

  String _generateSalt() {
    final rand = Random.secure();
    final bytes = List<int>.generate(16, (_) => rand.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await _dbService.database;
    final normalizedEmail = email.trim().toLowerCase();
    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);
    try {
      final id = await db.insert('users', {
        'name': name.trim(),
        'email': normalizedEmail,
        'password_hash': hash,
        'salt': salt,
        'created_at': DateTime.now().toIso8601String(),
      });
      final user = AppUser(
        id: id,
        name: name.trim(),
        email: normalizedEmail,
        createdAt: DateTime.now().toIso8601String(),
      );
      await _saveSession(user.id);
      return user;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw AuthException('An account with this email already exists.');
      }
      throw AuthException('Could not create account. Please try again.');
    }
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final db = await _dbService.database;
    final normalizedEmail = email.trim().toLowerCase();
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizedEmail],
      limit: 1,
    );
    if (rows.isEmpty) {
      throw AuthException('No account found for this email.');
    }
    final row = rows.first;
    final salt = row['salt'] as String;
    final expected = row['password_hash'] as String;
    final actual = _hashPassword(password, salt);
    if (actual != expected) {
      throw AuthException('Incorrect password.');
    }
    final user = AppUser(
      id: row['id'] as int,
      name: row['name'] as String,
      email: row['email'] as String,
      photoPath: row['photo_path'] as String?,
      createdAt: row['created_at'] as String,
    );
    await _saveSession(user.id);
    return user;
  }

  Future<AppUser> updateProfile({
    required String name,
    String? photoPath,
  }) async {
    final current = await getCurrentUser();
    if (current == null) {
      throw AuthException('Please sign in first.');
    }
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw AuthException('Display name cannot be empty.');
    }
    final db = await _dbService.database;
    await db.update(
      'users',
      {'name': trimmed, 'photo_path': photoPath},
      where: 'id = ?',
      whereArgs: [current.id],
    );
    return AppUser(
      id: current.id,
      name: trimmed,
      email: current.email,
      photoPath: photoPath,
      createdAt: current.createdAt,
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  Future<void> _saveSession(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_sessionKey, userId);
  }

  Future<AppUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt(_sessionKey);
    if (userId == null) return null;
    final db = await _dbService.database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) {
      await prefs.remove(_sessionKey);
      return null;
    }
    final row = rows.first;
    return AppUser(
      id: row['id'] as int,
      name: row['name'] as String,
      email: row['email'] as String,
      photoPath: row['photo_path'] as String?,
      createdAt: row['created_at'] as String,
    );
  }
}
