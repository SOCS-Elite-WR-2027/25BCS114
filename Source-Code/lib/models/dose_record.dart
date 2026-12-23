class DoseRecord {
  const DoseRecord({
    this.id,
    required this.userId,
    required this.petId,
    required this.medicationId,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.status,
    required this.loggedAt,
    this.notes = '',
  });

  final int? id;
  final int userId;
  final int petId;
  final int medicationId;
  final String scheduledDate; // yyyy-mm-dd
  final String scheduledTime; // HH:mm
  final String status; // given, skipped, missed
  final String loggedAt; // ISO
  final String notes;

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'pet_id': petId,
        'medication_id': medicationId,
        'scheduled_date': scheduledDate,
        'scheduled_time': scheduledTime,
        'status': status,
        'logged_at': loggedAt,
        'notes': notes,
      };

  factory DoseRecord.fromMap(Map<String, Object?> map) => DoseRecord(
        id: map['id'] as int?,
        userId: map['user_id'] as int,
        petId: map['pet_id'] as int,
        medicationId: map['medication_id'] as int,
        scheduledDate: (map['scheduled_date'] as String?) ?? '',
        scheduledTime: (map['scheduled_time'] as String?) ?? '',
        status: (map['status'] as String?) ?? '',
        loggedAt: (map['logged_at'] as String?) ?? '',
        notes: (map['notes'] as String?) ?? '',
      );
}
