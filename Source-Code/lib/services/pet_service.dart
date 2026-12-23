import '../models/pet.dart';
import 'auth_service.dart';
import 'db_service.dart';

class PetService {
  PetService({AuthService? auth, DbService? db})
    : _auth = auth ?? AuthService.instance,
      _db = db ?? DbService.instance;

  final AuthService _auth;
  final DbService _db;

  Future<int> addPet({
    required String name,
    required String type,
    required String breed,
    String? dateOfBirth,
    String? ageText,
    required String gender,
    double? weightKg,
    String allergies = '',
    String medicalConditions = '',
    String notes = '',
    String? photoPath,
  }) async {
    final user = await _auth.getCurrentUser();
    if (user == null) {
      throw Exception('Please sign in before adding a pet.');
    }
    final db = await _db.database;
    return db.insert('pets', {
      'user_id': user.id,
      'name': name.trim(),
      'type': type.trim(),
      'breed': breed.trim(),
      'date_of_birth': dateOfBirth,
      'age_text': ageText?.trim(),
      'gender': gender,
      'weight_kg': weightKg,
      'allergies': allergies.trim(),
      'medical_conditions': medicalConditions.trim(),
      'notes': notes.trim(),
      'photo_path': photoPath,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Pet>> getPetsForCurrentUser() async {
    final user = await _auth.getCurrentUser();
    if (user == null) return [];
    final db = await _db.database;
    final rows = await db.query(
      'pets',
      where: 'user_id = ?',
      whereArgs: [user.id],
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(Pet.fromMap).toList();
  }

  Future<Pet?> getPetById(int id) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return null;
    final db = await _db.database;
    final rows = await db.query(
      'pets',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, user.id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Pet.fromMap(rows.first);
  }

  Future<void> updatePet(Pet pet) async {
    final user = await _auth.getCurrentUser();
    if (user == null || pet.id == null) {
      throw Exception('Unable to update pet.');
    }
    final db = await _db.database;
    await db.update(
      'pets',
      {
        'name': pet.name.trim(),
        'type': pet.type.trim(),
        'breed': pet.breed.trim(),
        'date_of_birth': pet.dateOfBirth,
        'age_text': pet.ageText?.trim(),
        'gender': pet.gender,
        'weight_kg': pet.weightKg,
        'allergies': pet.allergies.trim(),
        'medical_conditions': pet.medicalConditions.trim(),
        'notes': pet.notes.trim(),
        'photo_path': pet.photoPath,
      },
      where: 'id = ? AND user_id = ?',
      whereArgs: [pet.id, user.id],
    );
  }

  Future<void> deletePet(int id) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return;
    final db = await _db.database;
    await db.delete(
      'pets',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, user.id],
    );
  }

  Future<List<Map<String, Object?>>> getActiveMedicationsForPet(
    int petId,
  ) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return [];
    final db = await _db.database;
    try {
      return await db.query(
        'medications',
        columns: ['id', 'name', 'dosage', 'dosage_unit', 'frequency'],
        where: 'pet_id = ? AND user_id = ? AND (status IS NULL OR status = ?)',
        whereArgs: [petId, user.id, 'active'],
        orderBy: 'name COLLATE NOCASE ASC',
      );
    } catch (_) {
      return [];
    }
  }
}
