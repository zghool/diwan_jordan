enum UserRole { mainAdmin, subAdmin }

class AppUser {
  const AppUser({
    required this.id,
    required this.role,
    this.hallId,
    required this.username,
  });

  final String id;
  final UserRole role;
  final String? hallId;
  final String username;

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
    id: map['id'] as String,
    role: UserRole.values.byName(map['role'] as String),
    hallId: map['hallId'] as String?,
    username: map['username'] as String,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'role': role.name,
    'hallId': hallId,
    'username': username,
  };

  AppUser copyWith({
    String? id,
    UserRole? role,
    String? hallId,
    String? username,
  }) => AppUser(
    id: id ?? this.id,
    role: role ?? this.role,
    hallId: hallId ?? this.hallId,
    username: username ?? this.username,
  );
}
