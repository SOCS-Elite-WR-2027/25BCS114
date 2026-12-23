import '../models/side_effect.dart';
import 'auth_service.dart';
import 'db_service.dart';

class SideEffectService {
  SideEffectService({AuthService? auth, DbService? db})
    : _auth = auth ?? AuthService.instance,
      _db = db ?? DbService.instance;

  final AuthService _auth;
  final DbService _db;

  static const disclaimer =
      'PawPulse does not diagnose medical conditions or replace veterinary advice. '
      'Contact a veterinarian immediately if your pet experiences concerning or serious symptoms.';

  Future<int> addSideEffect({
    required int petId,
    required int medicationId,
    required String symptoms,
    required DateTime observedAt,
    required String severity,
    String notes = '',
  }) async {
    final user = await _auth.getCurrentUser();
    if (user == null) throw Exception('Please sign in.');
    if (symptoms.trim().isEmpty) throw Exception('Symptoms are required.');
    final db = await _db.database;
    return db.insert('side_effects', {
      'user_id': user.id,
      'pet_id': petId,
      'medication_id': medicationId,
      'symptoms': symptoms.trim(),
      'observed_at': observedAt.toIso8601String(),
      'severity': severity,
      'notes': notes.trim(),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updateSideEffect({
    required int id,
    required int petId,
    required int medicationId,
    required String symptoms,
    required DateTime observedAt,
    required String severity,
    String notes = '',
  }) async {
    final user = await _auth.getCurrentUser();
    if (user == null) throw Exception('Please sign in.');
    if (symptoms.trim().isEmpty) throw Exception('Symptoms are required.');
    final db = await _db.database;
    await db.update(
      'side_effects',
      {
        'pet_id': petId,
        'medication_id': medicationId,
        'symptoms': symptoms.trim(),
        'observed_at': observedAt.toIso8601String(),
        'severity': severity,
        'notes': notes.trim(),
      },
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, user.id],
    );
  }

  Future<void> deleteSideEffect(int id) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return;
    final db = await _db.database;
    await db.delete(
      'side_effects',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, user.id],
    );
  }

  Future<List<SideEffect>> getForPet(int petId, {int limit = 50}) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return [];
    final db = await _db.database;
    final rows = await db.rawQuery(
      '''
      SELECT se.*, p.name AS pet_name, m.name AS medication_name
      FROM side_effects se
      LEFT JOIN pets p ON p.id = se.pet_id
      LEFT JOIN medications m ON m.id = se.medication_id
      WHERE se.user_id = ? AND se.pet_id = ?
      ORDER BY se.observed_at DESC
      LIMIT ?
    ''',
      [user.id, petId, limit],
    );
    return rows.map(SideEffect.fromMap).toList();
  }

  Future<List<SideEffect>> getForMedication(
    int medicationId, {
    int limit = 50,
  }) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return [];
    final db = await _db.database;
    final rows = await db.rawQuery(
      '''
      SELECT se.*, p.name AS pet_name, m.name AS medication_name
      FROM side_effects se
      LEFT JOIN pets p ON p.id = se.pet_id
      LEFT JOIN medications m ON m.id = se.medication_id
      WHERE se.user_id = ? AND se.medication_id = ?
      ORDER BY se.observed_at DESC
      LIMIT ?
    ''',
      [user.id, medicationId, limit],
    );
    return rows.map(SideEffect.fromMap).toList();
  }

  Future<List<SideEffect>> getRecent({
    int limit = 100,
    int? petId,
    int? medicationId,
    String? severity,
    String? query,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return [];
    final db = await _db.database;
    final where = StringBuffer('se.user_id = ?');
    final args = <Object?>[user.id];
    if (petId != null) {
      where.write(' AND se.pet_id = ?');
      args.add(petId);
    }
    if (medicationId != null) {
      where.write(' AND se.medication_id = ?');
      args.add(medicationId);
    }
    if (severity != null && severity.isNotEmpty) {
      where.write(' AND se.severity = ?');
      args.add(severity);
    }
    if (fromDate != null) {
      final start = DateTime(
        fromDate.year,
        fromDate.month,
        fromDate.day,
      ).toIso8601String();
      where.write(' AND se.observed_at >= ?');
      args.add(start);
    }
    if (toDate != null) {
      final end = DateTime(
        toDate.year,
        toDate.month,
        toDate.day,
        23,
        59,
        59,
        999,
      ).toIso8601String();
      where.write(' AND se.observed_at <= ?');
      args.add(end);
    }
    final rows = await db.rawQuery(
      '''
      SELECT se.*, p.name AS pet_name, m.name AS medication_name
      FROM side_effects se
      LEFT JOIN pets p ON p.id = se.pet_id
      LEFT JOIN medications m ON m.id = se.medication_id
      WHERE ${where.toString()}
      ORDER BY se.observed_at DESC
      LIMIT ?
    ''',
      [...args, limit],
    );
    var list = rows.map(SideEffect.fromMap).toList();
    final q = query?.trim().toLowerCase() ?? '';
    if (q.isNotEmpty) {
      list = list
          .where(
            (s) =>
                s.symptoms.toLowerCase().contains(q) ||
                s.notes.toLowerCase().contains(q) ||
                (s.petName?.toLowerCase().contains(q) ?? false) ||
                (s.medicationName?.toLowerCase().contains(q) ?? false) ||
                s.severity.toLowerCase().contains(q),
          )
          .toList();
    }
    return list;
  }
}
