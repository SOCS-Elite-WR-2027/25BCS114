import '../models/medication.dart';
import 'auth_service.dart';
import 'db_service.dart';

class MedicationService {
  MedicationService({AuthService? auth, DbService? db})
    : _auth = auth ?? AuthService.instance,
      _db = db ?? DbService.instance;

  final AuthService _auth;
  final DbService _db;

  Future<int> addMedication(Medication medication) async {
    final user = await _auth.getCurrentUser();
    if (user == null) {
      throw Exception('Please sign in before adding a medication.');
    }
    final db = await _db.database;
    final map = medication.toMap();
    map['user_id'] = user.id;
    map.remove('id');
    return db.insert('medications', map);
  }

  Future<void> updateMedication(Medication medication) async {
    final user = await _auth.getCurrentUser();
    if (user == null || medication.id == null) {
      throw Exception('Unable to update medication.');
    }
    final db = await _db.database;
    final map = medication.toMap();
    map.remove('id');
    map['user_id'] = user.id;
    await db.update(
      'medications',
      map,
      where: 'id = ? AND user_id = ?',
      whereArgs: [medication.id, user.id],
    );
  }

  Future<void> deleteMedication(int id) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return;
    final db = await _db.database;
    await db.delete(
      'medications',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, user.id],
    );
  }

  Future<List<Medication>> getMedications({int? petId}) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return [];
    final db = await _db.database;
    final where = StringBuffer('user_id = ?');
    final args = <Object?>[user.id];
    if (petId != null) {
      where.write(' AND pet_id = ?');
      args.add(petId);
    }
    final rows = await db.query(
      'medications',
      where: where.toString(),
      whereArgs: args,
      orderBy: 'created_at DESC',
    );
    return rows.map(Medication.fromMap).toList();
  }

  Future<Medication?> getById(int id) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return null;
    final db = await _db.database;
    final rows = await db.query(
      'medications',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, user.id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Medication.fromMap(rows.first);
  }

  Future<void> updateInventory({
    required int medicationId,
    required double remainingQuantity,
    double? totalQuantity,
    double? lowStockThreshold,
  }) async {
    final user = await _auth.getCurrentUser();
    if (user == null) throw Exception('Please sign in.');
    if (remainingQuantity < 0) {
      throw Exception('Remaining quantity cannot be negative.');
    }
    if (totalQuantity != null && totalQuantity < 0) {
      throw Exception('Total quantity cannot be negative.');
    }
    if (totalQuantity != null && remainingQuantity > totalQuantity) {
      throw Exception(
        'Remaining quantity cannot be greater than total quantity.',
      );
    }
    final db = await _db.database;
    await db.update(
      'medications',
      {
        'remaining_quantity': remainingQuantity,
        'total_quantity': totalQuantity,
        'low_stock_threshold': lowStockThreshold,
      },
      where: 'id = ? AND user_id = ?',
      whereArgs: [medicationId, user.id],
    );
  }
}
