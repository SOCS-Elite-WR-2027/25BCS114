import '../models/medication.dart';
import 'auth_service.dart';
import 'db_service.dart';

class DoseLogService {
  DoseLogService({AuthService? auth, DbService? db})
      : _auth = auth ?? AuthService.instance,
        _db = db ?? DbService.instance;

  final AuthService _auth;
  final DbService _db;

  Future<void> logDose({
    required Medication medication,
    required String status, // given|skipped|missed
    required DateTime when,
    String notes = '',
    String? scheduledTime,
  }) async {
    final user = await _auth.getCurrentUser();
    if (user == null) throw Exception('Please sign in.');
    if (medication.id == null) throw Exception('Medication not saved.');
    final db = await _db.database;
    final date = _dateOnly(when);
    final time = scheduledTime ?? _timeOfDay(when);
    await db.insert('dose_records', {
      'user_id': user.id,
      'pet_id': medication.petId,
      'medication_id': medication.id,
      'scheduled_date': date,
      'scheduled_time': time,
      'status': status,
      'logged_at': when.toIso8601String(),
      'notes': notes.trim(),
    });

    if (status == 'given' && medication.remainingQuantity != null) {
      final next = (medication.remainingQuantity! - 1);
      await db.update(
        'medications',
        {'remaining_quantity': next < 0 ? 0 : next},
        where: 'id = ? AND user_id = ?',
        whereArgs: [medication.id, user.id],
      );
    }
  }

  Future<List<Map<String, Object?>>> getRecentLogs({int? petId, int limit = 20}) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return [];
    final db = await _db.database;
    final where = StringBuffer('dr.user_id = ?');
    final args = <Object?>[user.id];
    if (petId != null) {
      where.write(' AND dr.pet_id = ?');
      args.add(petId);
    }
    return db.rawQuery('''
      SELECT dr.*, m.name AS medication_name, p.name AS pet_name
      FROM dose_records dr
      LEFT JOIN medications m ON m.id = dr.medication_id
      LEFT JOIN pets p ON p.id = dr.pet_id
      WHERE ${where.toString()}
      ORDER BY dr.logged_at DESC
      LIMIT ?
    ''', [...args, limit]);
  }

  static String _dateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  static String _timeOfDay(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
