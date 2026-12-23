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
}
