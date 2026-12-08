class Hall {
  const Hall({
    required this.id,
    required this.nameAr,
    required this.governorateId,
    required this.subRegionId,
    required this.address,
    required this.lat,
    required this.lng,
    required this.sizeSqm,
    required this.capacity,
    this.subAdminId,
    required this.phone,
    required this.email,
    this.imageUrl,
  });

  final String id;
  final String nameAr;
  final String governorateId;
  final String subRegionId;
  final String address;
  final double lat;
  final double lng;
  final double sizeSqm;
  final int capacity;
  final String? subAdminId;
  final String phone;
  final String email;
  final String? imageUrl;

  factory Hall.fromMap(Map<String, dynamic> map) => Hall(
    id: map['id'] as String,
    nameAr: map['nameAr'] as String,
    governorateId: map['governorateId'] as String,
    subRegionId: map['subRegionId'] as String,
    address: map['address'] as String,
    lat: (map['lat'] as num).toDouble(),
    lng: (map['lng'] as num).toDouble(),
    sizeSqm: (map['sizeSqm'] as num).toDouble(),
    capacity: map['capacity'] as int,
    subAdminId: map['subAdminId'] as String?,
    phone: map['phone'] as String,
    email: map['email'] as String,
    imageUrl: map['imageUrl'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'nameAr': nameAr,
    'governorateId': governorateId,
    'subRegionId': subRegionId,
    'address': address,
    'lat': lat,
    'lng': lng,
    'sizeSqm': sizeSqm,
    'capacity': capacity,
    'subAdminId': subAdminId,
    'phone': phone,
    'email': email,
    'imageUrl': imageUrl,
  };

  Hall copyWith({
    String? id,
    String? nameAr,
    String? governorateId,
    String? subRegionId,
    String? address,
    double? lat,
    double? lng,
    double? sizeSqm,
    int? capacity,
    String? subAdminId,
    String? phone,
    String? email,
    String? imageUrl,
  }) => Hall(
    id: id ?? this.id,
    nameAr: nameAr ?? this.nameAr,
    governorateId: governorateId ?? this.governorateId,
    subRegionId: subRegionId ?? this.subRegionId,
    address: address ?? this.address,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    sizeSqm: sizeSqm ?? this.sizeSqm,
    capacity: capacity ?? this.capacity,
    subAdminId: subAdminId ?? this.subAdminId,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    imageUrl: imageUrl ?? this.imageUrl,
  );
}
