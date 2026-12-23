class Pet {
  const Pet({
    this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.breed,
    this.dateOfBirth,
    this.ageText,
    required this.gender,
    this.weightKg,
    this.allergies = '',
    this.medicalConditions = '',
    this.notes = '',
    this.photoPath,
    required this.createdAt,
  });

  final int? id;
  final int userId;
  final String name;
  final String type;
  final String breed;
  final String? dateOfBirth; // ISO date yyyy-mm-dd
  final String? ageText;
  final String gender;
  final double? weightKg;
  final String allergies;
  final String medicalConditions;
  final String notes;
  final String? photoPath;
  final String createdAt;

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'type': type,
        'breed': breed,
        'date_of_birth': dateOfBirth,
        'age_text': ageText,
        'gender': gender,
        'weight_kg': weightKg,
        'allergies': allergies,
        'medical_conditions': medicalConditions,
        'notes': notes,
        'photo_path': photoPath,
        'created_at': createdAt,
      };

  factory Pet.fromMap(Map<String, Object?> map) => Pet(
        id: map['id'] as int?,
        userId: map['user_id'] as int,
        name: (map['name'] as String?) ?? '',
        type: (map['type'] as String?) ?? '',
        breed: (map['breed'] as String?) ?? '',
        dateOfBirth: map['date_of_birth'] as String?,
        ageText: map['age_text'] as String?,
        gender: (map['gender'] as String?) ?? '',
        weightKg: (map['weight_kg'] as num?)?.toDouble(),
        allergies: (map['allergies'] as String?) ?? '',
        medicalConditions: (map['medical_conditions'] as String?) ?? '',
        notes: (map['notes'] as String?) ?? '',
        photoPath: map['photo_path'] as String?,
        createdAt: (map['created_at'] as String?) ?? '',
      );

  String get ageOrDobLabel {
    if (dateOfBirth != null && dateOfBirth!.isNotEmpty) return dateOfBirth!;
    if (ageText != null && ageText!.isNotEmpty) return ageText!;
    return 'Not specified';
  }
}

