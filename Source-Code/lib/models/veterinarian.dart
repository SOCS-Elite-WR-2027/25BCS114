class Veterinarian {
  const Veterinarian({
    this.id,
    required this.userId,
    required this.name,
    this.clinicName = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.notes = '',
    this.petId,
    this.petName,
    required this.createdAt,
  });

  final int? id;
  final int userId;
  final String name;
  final String clinicName;
  final String phone;
  final String email;
  final String address;
  final String notes;
  final int? petId;
  final String? petName;
  final String createdAt;

  Map<String, Object?> toMap() => {
    'id': id,
    'user_id': userId,
    'pet_id': petId,
    'name': name,
    'clinic_name': clinicName,
    'phone': phone,
    'email': email,
    'address': address,
    'notes': notes,
    'created_at': createdAt,
  };

  factory Veterinarian.fromMap(Map<String, Object?> map) => Veterinarian(
    id: map['id'] as int?,
    userId: map['user_id'] as int,
    petId: map['pet_id'] as int?,
    name: (map['name'] as String?) ?? '',
    clinicName: (map['clinic_name'] as String?) ?? '',
    phone: (map['phone'] as String?) ?? '',
    email: (map['email'] as String?) ?? '',
    address: (map['address'] as String?) ?? '',
    notes: (map['notes'] as String?) ?? '',
    petName: map['pet_name'] as String?,
    createdAt: (map['created_at'] as String?) ?? '',
  );
}
