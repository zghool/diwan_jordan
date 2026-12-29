enum UserRole { mainAdmin, subAdmin, guest }

class AppUser {
  const AppUser({
    required this.id,
    required this.role,
    this.hallId,
    required this.username,
    this.governorateId,
    this.subRegionId,
  });

  final String id;
  final UserRole role;
  final String? hallId;
  final String username;
  final String? governorateId;
  final String? subRegionId;

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
    id: map['id'] as String,
    role: UserRole.values.byName(map['role'] as String),
    hallId: map['hallId'] as String?,
    username: map['username'] as String,
    governorateId: map['governorateId'] as String?,
    subRegionId: (map['subRegionId'] ?? map['regionId']) as String?,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'role': role.name,
    'hallId': hallId,
    'username': username,
    'governorateId': governorateId,
    'subRegionId': subRegionId,
    'regionId': subRegionId,
  };

  AppUser copyWith({
    String? id,
    UserRole? role,
    String? hallId,
    String? username,
    String? governorateId,
    String? subRegionId,
  }) => AppUser(
    id: id ?? this.id,
    role: role ?? this.role,
    hallId: hallId ?? this.hallId,
    username: username ?? this.username,
    governorateId: governorateId ?? this.governorateId,
    subRegionId: subRegionId ?? this.subRegionId,
  );
}
