class SideEffect {
  const SideEffect({
    this.id,
    required this.userId,
    required this.petId,
    required this.medicationId,
    required this.symptoms,
    required this.observedAt,
    required this.severity,
    this.notes = '',
    this.petName,
    this.medicationName,
  });

  final int? id;
  final int userId;
  final int petId;
  final int medicationId;
  final String symptoms;
  final String observedAt; // ISO datetime
  final String severity; // Mild/Moderate/Severe
  final String notes;
  final String? petName;
  final String? medicationName;

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'pet_id': petId,
        'medication_id': medicationId,
        'symptoms': symptoms,
        'observed_at': observedAt,
        'severity': severity,
        'notes': notes,
      };

  factory SideEffect.fromMap(Map<String, Object?> map) => SideEffect(
        id: map['id'] as int?,
        userId: map['user_id'] as int,
        petId: map['pet_id'] as int,
        medicationId: map['medication_id'] as int,
        symptoms: (map['symptoms'] as String?) ?? '',
        observedAt: (map['observed_at'] as String?) ?? '',
        severity: (map['severity'] as String?) ?? '',
        notes: (map['notes'] as String?) ?? '',
        petName: map['pet_name'] as String?,
        medicationName: map['medication_name'] as String?,
      );
}
