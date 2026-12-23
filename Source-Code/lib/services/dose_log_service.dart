import '../models/medication.dart';
import 'auth_service.dart';
import 'db_service.dart';

class ScheduledDose {
  const ScheduledDose({
    required this.medication,
    required this.petName,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.status,
  });

  final Medication medication;
  final String petName;
  final String scheduledDate; // yyyy-mm-dd
  final String scheduledTime; // HH:mm
  final String status; // due, given, skipped, missed

  DateTime get scheduledDateTime {
    final d = DateTime.parse(scheduledDate);
    final parts = scheduledTime.split(':');
    final h = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 0 : 0;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return DateTime(d.year, d.month, d.day, h, m);
  }
}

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

    final existing = await db.query(
      'dose_records',
      columns: ['id', 'status'],
      where: 'user_id = ? AND medication_id = ? AND scheduled_date = ? AND scheduled_time = ?',
      whereArgs: [user.id, medication.id, date, time],
      limit: 1,
    );
    final previousStatus = existing.isEmpty
        ? null
        : existing.first['status'] as String?;

    final data = {
      'user_id': user.id,
      'pet_id': medication.petId,
      'medication_id': medication.id,
      'scheduled_date': date,
      'scheduled_time': time,
      'status': status,
      'logged_at': when.toIso8601String(),
      'notes': notes.trim(),
    };
    if (existing.isEmpty) {
      await db.insert('dose_records', data);
    } else {
      await db.update(
        'dose_records',
        data,
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }

    // Accurately adjust remaining stock only on status transition to/from 'given'.
    if (medication.remainingQuantity != null) {
      final medRows = await db.query(
        'medications',
        columns: ['remaining_quantity', 'total_quantity'],
        where: 'id = ? AND user_id = ?',
        whereArgs: [medication.id, user.id],
        limit: 1,
      );
      if (medRows.isNotEmpty) {
        final current = (medRows.first['remaining_quantity'] as num?)
            ?.toDouble();
        final total = (medRows.first['total_quantity'] as num?)?.toDouble();
        if (current != null) {
          double? next;
          if (status == 'given' && previousStatus != 'given') {
            next = (current - 1) < 0 ? 0 : (current - 1);
          } else if (status != 'given' && previousStatus == 'given') {
            final restored = current + 1;
            next = (total != null && restored > total) ? total : restored;
          }
          if (next != null) {
            await db.update(
              'medications',
              {'remaining_quantity': next},
              where: 'id = ? AND user_id = ?',
              whereArgs: [medication.id, user.id],
            );
          }
        }
      }
    }
  }

  Future<List<ScheduledDose>> getScheduledDosesForDate(
    DateTime date, {
    int? petId,
  }) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return [];
    final db = await _db.database;

    final where = StringBuffer(
      'm.user_id = ? AND (m.status IS NULL OR m.status = ?)',
    );
    final args = <Object?>[user.id, 'active'];
    if (petId != null) {
      where.write(' AND m.pet_id = ?');
      args.add(petId);
    }
    final rows = await db.rawQuery('''
      SELECT m.*, p.name AS pet_name
      FROM medications m
      LEFT JOIN pets p ON p.id = m.pet_id
      WHERE ${where.toString()}
      ORDER BY p.name COLLATE NOCASE ASC, m.name COLLATE NOCASE ASC
    ''', args);

    final dayKey = _dateOnly(date);
    final records = await db.query(
      'dose_records',
      where: petId == null
          ? 'user_id = ? AND scheduled_date = ?'
          : 'user_id = ? AND scheduled_date = ? AND pet_id = ?',
      whereArgs: petId == null ? [user.id, dayKey] : [user.id, dayKey, petId],
    );
    final statusByKey = <String, String>{};
    for (final r in records) {
      final key = '${r['medication_id']}-${r['scheduled_time']}';
      statusByKey[key] = (r['status'] as String?) ?? 'due';
    }

    final result = <ScheduledDose>[];
    for (final row in rows) {
      final med = Medication.fromMap(row);
      if (!_isScheduledOnDate(med, date)) continue;
      for (final time in med.scheduleTimes) {
        final key = '${med.id}-$time';
        result.add(
          ScheduledDose(
            medication: med,
            petName: (row['pet_name'] as String?) ?? 'Pet',
            scheduledDate: dayKey,
            scheduledTime: time,
            status: statusByKey[key] ?? 'due',
          ),
        );
      }
    }
    result.sort((a, b) {
      final c = a.scheduledTime.compareTo(b.scheduledTime);
      if (c != 0) return c;
      return a.petName.toLowerCase().compareTo(b.petName.toLowerCase());
    });
    return result;
  }

  Future<int> markOverdueAsMissed(
    DateTime now, {
    DateTime? date,
    int? petId,
  }) async {
    final targetDate = date ?? now;
    final doses = await getScheduledDosesForDate(targetDate, petId: petId);
    var count = 0;
    for (final dose in doses) {
      if (dose.status != 'due') continue;
      if (dose.scheduledDateTime.isAfter(now)) continue;
      await logDose(
        medication: dose.medication,
        status: 'missed',
        when: dose.scheduledDateTime,
        scheduledTime: dose.scheduledTime,
        notes: 'Automatically marked as missed.',
      );
      count++;
    }
    return count;
  }

  Future<List<ScheduledDose>> getMissedDoses({int? petId, int days = 7}) async {
    final now = DateTime.now();
    final result = <ScheduledDose>[];
    for (var i = 0; i < days; i++) {
      final date = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: i));
      final doses = await getScheduledDosesForDate(date, petId: petId);
      for (final dose in doses) {
        final isPast = dose.scheduledDateTime.isBefore(now);
        if (dose.status == 'missed' || (dose.status == 'due' && isPast)) {
          result.add(
            dose.status == 'due'
                ? ScheduledDose(
                    medication: dose.medication,
                    petName: dose.petName,
                    scheduledDate: dose.scheduledDate,
                    scheduledTime: dose.scheduledTime,
                    status: 'missed',
                  )
                : dose,
          );
        }
      }
    }
    return result;
  }

  bool _isScheduledOnDate(Medication med, DateTime date) {
    final start = DateTime.tryParse(med.startDate);
    if (start == null) return false;
    final day = DateTime(date.year, date.month, date.day);
    final startDay = DateTime(start.year, start.month, start.day);
    if (day.isBefore(startDay)) return false;
    final end = med.endDate == null || med.endDate!.trim().isEmpty
        ? null
        : DateTime.tryParse(med.endDate!);
    if (end != null) {
      final endDay = DateTime(end.year, end.month, end.day);
      if (day.isAfter(endDay)) return false;
    }
    switch (med.frequencyType) {
      case 'weekly':
      case 'custom':
        final weekday = _weekdayShort(day.weekday);
        return med.scheduleDays.contains(weekday);
      case 'once_daily':
      case 'multiple_daily':
      default:
        return true;
    }
  }

  String _weekdayShort(int weekday) {
    const map = {
      DateTime.monday: 'Mon',
      DateTime.tuesday: 'Tue',
      DateTime.wednesday: 'Wed',
      DateTime.thursday: 'Thu',
      DateTime.friday: 'Fri',
      DateTime.saturday: 'Sat',
      DateTime.sunday: 'Sun',
    };
    return map[weekday] ?? 'Mon';
  }

  Future<List<Map<String, Object?>>> getRecentLogs({
    int? petId,
    int? medicationId,
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
    String? query,
    int limit = 100,
  }) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return [];
    final db = await _db.database;
    final where = StringBuffer('dr.user_id = ?');
    final args = <Object?>[user.id];
    if (petId != null) {
      where.write(' AND dr.pet_id = ?');
      args.add(petId);
    }
    if (medicationId != null) {
      where.write(' AND dr.medication_id = ?');
      args.add(medicationId);
    }
    if (status != null && status.isNotEmpty) {
      where.write(' AND dr.status = ?');
      args.add(status);
    }
    if (fromDate != null) {
      where.write(' AND dr.scheduled_date >= ?');
      args.add(_dateOnly(fromDate));
    }
    if (toDate != null) {
      where.write(' AND dr.scheduled_date <= ?');
      args.add(_dateOnly(toDate));
    }
    final rows = await db.rawQuery(
      '''
      SELECT dr.*, m.name AS medication_name, p.name AS pet_name
      FROM dose_records dr
      LEFT JOIN medications m ON m.id = dr.medication_id
      LEFT JOIN pets p ON p.id = dr.pet_id
      WHERE ${where.toString()}
      ORDER BY dr.scheduled_date DESC, dr.scheduled_time DESC, dr.logged_at DESC
      LIMIT ?
    ''',
      [...args, limit],
    );
    final q = query?.trim().toLowerCase() ?? '';
    if (q.isEmpty) return rows;
    return rows.where((row) {
      final pet = ((row['pet_name'] as String?) ?? '').toLowerCase();
      final med = ((row['medication_name'] as String?) ?? '').toLowerCase();
      final notes = ((row['notes'] as String?) ?? '').toLowerCase();
      final st = ((row['status'] as String?) ?? '').toLowerCase();
      return pet.contains(q) ||
          med.contains(q) ||
          notes.contains(q) ||
          st.contains(q);
    }).toList();
  }

  static String _dateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _timeOfDay(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
