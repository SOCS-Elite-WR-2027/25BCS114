class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    this.photoPath,
  });

  final int id;
  final String name;
  final String email;
  final String createdAt;
  final String? photoPath;

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'photo_path': photoPath,
    'created_at': createdAt,
  };

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
    id: map['id'] as int,
    name: map['name'] as String,
    email: map['email'] as String,
    photoPath: map['photo_path'] as String?,
    createdAt: map['created_at'] as String,
  );
}
