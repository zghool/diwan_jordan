class SubRegion {
  const SubRegion({
    required this.id,
    required this.governorateId,
    required this.nameAr,
  });

  final String id;
  final String governorateId;
  final String nameAr;

  factory SubRegion.fromMap(Map<String, dynamic> map) => SubRegion(
    id: map['id'] as String,
    governorateId: map['governorateId'] as String,
    nameAr: map['nameAr'] as String,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'governorateId': governorateId,
    'nameAr': nameAr,
  };

  SubRegion copyWith({String? id, String? governorateId, String? nameAr}) =>
      SubRegion(
        id: id ?? this.id,
        governorateId: governorateId ?? this.governorateId,
        nameAr: nameAr ?? this.nameAr,
      );
}
