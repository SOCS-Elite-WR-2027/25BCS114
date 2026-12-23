class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  final int id;
  final String name;
  final String email;
  final String createdAt;

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'created_at': createdAt,
      };

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
        id: map['id'] as int,
        name: map['name'] as String,
        email: map['email'] as String,
        createdAt: map['created_at'] as String,
      );
}
