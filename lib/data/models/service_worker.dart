class ServiceWorker {
  const ServiceWorker({
    required this.id,
    required this.name,
    required this.phone,
    required this.birthday,
    required this.serviceId,
    required this.governorateId,
    required this.subRegionId,
  });

  final String id;
  final String name;
  final String phone;
  final DateTime birthday;
  final String serviceId;
  final String governorateId;
  final String subRegionId;

  int get age {
    final now = DateTime.now();
    var years = now.year - birthday.year;
    if (now.month < birthday.month ||
        (now.month == birthday.month && now.day < birthday.day)) {
      years--;
    }
    return years;
  }

  factory ServiceWorker.fromMap(Map<String, dynamic> map) => ServiceWorker(
    id: map['id'] as String,
    name: map['name'] as String,
    phone: map['phone'] as String,
    birthday: DateTime.parse(map['birthday'] as String),
    serviceId: map['serviceId'] as String,
    governorateId: map['governorateId'] as String,
    subRegionId: map['subRegionId'] as String,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'phone': phone,
    'birthday': birthday.toIso8601String(),
    'serviceId': serviceId,
    'governorateId': governorateId,
    'subRegionId': subRegionId,
  };

  ServiceWorker copyWith({
    String? id,
    String? name,
    String? phone,
    DateTime? birthday,
    String? serviceId,
    String? governorateId,
    String? subRegionId,
  }) => ServiceWorker(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    birthday: birthday ?? this.birthday,
    serviceId: serviceId ?? this.serviceId,
    governorateId: governorateId ?? this.governorateId,
    subRegionId: subRegionId ?? this.subRegionId,
  );
}
