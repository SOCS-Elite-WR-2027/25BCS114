import '../models/app_user.dart';
import 'auth_service.dart';
import 'db_service.dart';

class DashboardStats {
  const DashboardStats({
    required this.user,
    required this.petCount,
    required this.activeMedicationCount,
    required this.dueTodayCount,
    required this.completedTodayCount,
    required this.missedTodayCount,
  });

  final AppUser? user;
  final int petCount;
  final int activeMedicationCount;
  final int dueTodayCount;
  final int completedTodayCount;
  final int missedTodayCount;
}

class DashboardService {
  DashboardService({AuthService? auth, DbService? db})
      : _auth = auth ?? AuthService.instance,
        _db = db ?? DbService.instance;

  final AuthService _auth;
  final DbService _db;

  Future<DashboardStats> load() async {
    final user = await _auth.getCurrentUser();
    if (user == null) {
      return const DashboardStats(
        user: null,
        petCount: 0,
        activeMedicationCount: 0,
        dueTodayCount: 0,
        completedTodayCount: 0,
        missedTodayCount: 0,
      );
    }

    final database = await _db.database;

    Future<int> count(String table, {String? where, List<Object?>? whereArgs}) async {
      final rows = await database.query(table, columns: ['COUNT(*) AS c'], where: where, whereArgs: whereArgs);
      final value = rows.first['c'];
      if (value is int) return value;
      if (value is num) return value.toInt();
      return 0;
    }

    // Tables for pets/medications/doses are added in later stages; handle gracefully.
    Future<int> safeCount(String table, {String? where, List<Object?>? whereArgs}) async {
      try {
        return await count(table, where: where, whereArgs: whereArgs);
      } catch (_) {
        return 0;
      }
    }

    final petCount = await safeCount('pets', where: 'user_id = ?', whereArgs: [user.id]);
    final activeMedicationCount = await safeCount(
      'medications',
      where: 'user_id = ? AND (status IS NULL OR status = ?)',
      whereArgs: [user.id, 'active'],
    );
    final today = DateTime.now();
    final day = '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final dueTodayCount = await safeCount('dose_records', where: 'user_id = ? AND scheduled_date = ?', whereArgs: [user.id, day]);
    final completedTodayCount = await safeCount(
      'dose_records',
      where: 'user_id = ? AND scheduled_date = ? AND status = ?',
      whereArgs: [user.id, day, 'given'],
    );
    final missedTodayCount = await safeCount(
      'dose_records',
      where: 'user_id = ? AND scheduled_date = ? AND status = ?',
      whereArgs: [user.id, day, 'missed'],
    );

    return DashboardStats(
      user: user,
      petCount: petCount,
      activeMedicationCount: activeMedicationCount,
      dueTodayCount: dueTodayCount,
      completedTodayCount: completedTodayCount,
      missedTodayCount: missedTodayCount,
    );
  }
}
