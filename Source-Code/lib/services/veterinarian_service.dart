import '../models/veterinarian.dart';
import 'auth_service.dart';
import 'db_service.dart';

class VeterinarianService {
  VeterinarianService({AuthService? auth, DbService? db})
    : _auth = auth ?? AuthService.instance,
      _db = db ?? DbService.instance;

  final AuthService _auth;
  final DbService _db;

  Future<int> addVeterinarian({
    required String name,
    String clinicName = '',
    String phone = '',
    String email = '',
    String address = '',
    String notes = '',
    int? petId,
  }) async {
    final user = await _auth.getCurrentUser();
    if (user == null) throw Exception('Please sign in.');
    if (name.trim().isEmpty) throw Exception('Veterinarian name is required.');
    final db = await _db.database;
    return db.insert('veterinarians', {
      'user_id': user.id,
      'pet_id': petId,
      'name': name.trim(),
      'clinic_name': clinicName.trim(),
      'phone': phone.trim(),
      'email': email.trim(),
      'address': address.trim(),
      'notes': notes.trim(),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updateVeterinarian(Veterinarian vet) async {
    final user = await _auth.getCurrentUser();
    if (user == null || vet.id == null) {
      throw Exception('Unable to update veterinarian.');
    }
    if (vet.name.trim().isEmpty) {
      throw Exception('Veterinarian name is required.');
    }
    final db = await _db.database;
    await db.update(
      'veterinarians',
      {
        'pet_id': vet.petId,
        'name': vet.name.trim(),
        'clinic_name': vet.clinicName.trim(),
        'phone': vet.phone.trim(),
        'email': vet.email.trim(),
        'address': vet.address.trim(),
        'notes': vet.notes.trim(),
      },
      where: 'id = ? AND user_id = ?',
      whereArgs: [vet.id, user.id],
    );
  }

  Future<void> deleteVeterinarian(int id) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return;
    final db = await _db.database;
    await db.delete(
      'veterinarians',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, user.id],
    );
  }

  Future<List<Veterinarian>> getAll({int? petId}) async {
    final user = await _auth.getCurrentUser();
    if (user == null) return [];
    final db = await _db.database;
    final where = StringBuffer('v.user_id = ?');
    final args = <Object?>[user.id];
    if (petId != null) {
      where.write(' AND (v.pet_id = ? OR v.pet_id IS NULL)');
      args.add(petId);
    }
    final rows = await db.rawQuery('''
      SELECT v.*, p.name AS pet_name
      FROM veterinarians v
      LEFT JOIN pets p ON p.id = v.pet_id
      WHERE ${where.toString()}
      ORDER BY v.name COLLATE NOCASE ASC
    ''', args);
    return rows.map(Veterinarian.fromMap).toList();
  }
}
