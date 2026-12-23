import '../models/app_user.dart';
import '../models/medication.dart';
import '../models/pet.dart';
import 'app_preferences.dart';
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
    required this.pets,
    required this.selectedPet,
    this.lowStockMedications = const [],
  });

  final AppUser? user;
  final int petCount;
  final int activeMedicationCount;
  final int dueTodayCount;
  final int completedTodayCount;
  final int missedTodayCount;
  final List<Pet> pets;
  final Pet? selectedPet;
  final List<Medication> lowStockMedications;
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
        pets: [],
        selectedPet: null,
      );
    }

    final database = await _db.database;

    Future<int> count(
      String table, {
      String? where,
      List<Object?>? whereArgs,
    }) async {
      final rows = await database.query(
        table,
        columns: ['COUNT(*) AS c'],
        where: where,
        whereArgs: whereArgs,
      );
      final value = rows.first['c'];
      if (value is int) return value;
      if (value is num) return value.toInt();
      return 0;
    }

    // Tables for pets/medications/doses are added in later stages; handle gracefully.
    Future<int> safeCount(
      String table, {
      String? where,
      List<Object?>? whereArgs,
    }) async {
      try {
        return await count(table, where: where, whereArgs: whereArgs);
      } catch (_) {
        return 0;
      }
    }

    final petRows = await database.query(
      'pets',
      where: 'user_id = ?',
      whereArgs: [user.id],
      orderBy: 'name COLLATE NOCASE ASC',
    );
    final pets = petRows.map(Pet.fromMap).toList();
    final prefs = await AppPreferences.load();
    final selectedId = prefs.selectedPetIdForUser(user.id);
    Pet? selectedPet;
    if (selectedId != null) {
      for (final pet in pets) {
        if (pet.id == selectedId) {
          selectedPet = pet;
          break;
        }
      }
      if (selectedPet == null) {
        await prefs.setSelectedPetIdForUser(user.id, null);
      }
    }

    final petFilter = selectedPet?.id;
    final petCount = pets.length;
    final activeMedicationCount = petFilter == null
        ? await safeCount(
            'medications',
            where: 'user_id = ? AND (status IS NULL OR status = ?)',
            whereArgs: [user.id, 'active'],
          )
        : await safeCount(
            'medications',
            where:
                'user_id = ? AND pet_id = ? AND (status IS NULL OR status = ?)',
            whereArgs: [user.id, petFilter, 'active'],
          );
    final today = DateTime.now();
    final day =
        '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final dueTodayCount = petFilter == null
        ? await safeCount(
            'dose_records',
            where: 'user_id = ? AND scheduled_date = ?',
            whereArgs: [user.id, day],
          )
        : await safeCount(
            'dose_records',
            where: 'user_id = ? AND pet_id = ? AND scheduled_date = ?',
            whereArgs: [user.id, petFilter, day],
          );
    final completedTodayCount = petFilter == null
        ? await safeCount(
            'dose_records',
            where: 'user_id = ? AND scheduled_date = ? AND status = ?',
            whereArgs: [user.id, day, 'given'],
          )
        : await safeCount(
            'dose_records',
            where: 'user_id = ? AND pet_id = ? AND scheduled_date = ? AND status = ?',
            whereArgs: [user.id, petFilter, day, 'given'],
          );
    final missedTodayCount = petFilter == null
        ? await safeCount(
            'dose_records',
            where: 'user_id = ? AND scheduled_date = ? AND status = ?',
            whereArgs: [user.id, day, 'missed'],
          )
        : await safeCount(
            'dose_records',
            where: 'user_id = ? AND pet_id = ? AND scheduled_date = ? AND status = ?',
            whereArgs: [user.id, petFilter, day, 'missed'],
          );

    List<Medication> lowStockMedications = const [];
    try {
      final medRows = petFilter == null
          ? await database.query(
              'medications',
              where: 'user_id = ? AND (status IS NULL OR status = ?)',
              whereArgs: [user.id, 'active'],
            )
          : await database.query(
              'medications',
              where: 'user_id = ? AND pet_id = ? AND (status IS NULL OR status = ?)',
              whereArgs: [user.id, petFilter, 'active'],
            );
      lowStockMedications = medRows
          .map(Medication.fromMap)
          .where((m) => m.isLowStock)
          .toList();
    } catch (_) {
      lowStockMedications = const [];
    }

    return DashboardStats(
      user: user,
      petCount: petCount,
      activeMedicationCount: activeMedicationCount,
      dueTodayCount: dueTodayCount,
      completedTodayCount: completedTodayCount,
      missedTodayCount: missedTodayCount,
      pets: pets,
      selectedPet: selectedPet,
      lowStockMedications: lowStockMedications,
    );
  }

  Future<void> setSelectedPet(int? petId) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return;
    final prefs = await AppPreferences.load();
    await prefs.setSelectedPetIdForUser(user.id, petId);
  }
}
