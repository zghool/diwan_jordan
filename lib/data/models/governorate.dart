class Governorate {
  const Governorate({required this.id, required this.nameAr});

  final String id;
  final String nameAr;

  factory Governorate.fromMap(Map<String, dynamic> map) =>
      Governorate(id: map['id'] as String, nameAr: map['nameAr'] as String);

  Map<String, dynamic> toMap() => {'id': id, 'nameAr': nameAr};

  Governorate copyWith({String? id, String? nameAr}) =>
      Governorate(id: id ?? this.id, nameAr: nameAr ?? this.nameAr);
}
