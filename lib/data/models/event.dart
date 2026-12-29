enum DiwanEventType {
  death,
  party,
  other;

  String get labelAr => switch (this) {
    DiwanEventType.death => 'وفاة',
    DiwanEventType.party => 'حفل',
    DiwanEventType.other => 'أخرى',
  };
}

class DiwanEvent {
  const DiwanEvent({
    required this.id,
    required this.hallId,
    required this.type,
    required this.startAt,
    required this.endAt,
    required this.isActive,
    this.notes,
    required this.createdBy,
    this.title,
  });

  final String id;
  final String hallId;
  final DiwanEventType type;
  final DateTime startAt;
  final DateTime endAt;
  final bool isActive;
  final String? notes;
  final String createdBy;
  final String? title;

  factory DiwanEvent.fromMap(Map<String, dynamic> map) => DiwanEvent(
    id: map['id'] as String,
    hallId: map['hallId'] as String,
    type: DiwanEventType.values.byName(map['type'] as String),
    startAt: DateTime.parse(map['startAt'] as String),
    endAt: DateTime.parse(map['endAt'] as String),
    isActive: map['isActive'] as bool,
    notes: map['notes'] as String?,
    createdBy: map['createdBy'] as String,
    title: map['title'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'hallId': hallId,
    'type': type.name,
    'startAt': startAt.toIso8601String(),
    'endAt': endAt.toIso8601String(),
    'isActive': isActive,
    'notes': notes,
    'createdBy': createdBy,
    'title': title,
  };

  DiwanEvent copyWith({
    String? id,
    String? hallId,
    DiwanEventType? type,
    DateTime? startAt,
    DateTime? endAt,
    bool? isActive,
    String? notes,
    String? createdBy,
    String? title,
  }) => DiwanEvent(
    id: id ?? this.id,
    hallId: hallId ?? this.hallId,
    type: type ?? this.type,
    startAt: startAt ?? this.startAt,
    endAt: endAt ?? this.endAt,
    isActive: isActive ?? this.isActive,
    notes: notes ?? this.notes,
    createdBy: createdBy ?? this.createdBy,
    title: title ?? this.title,
  );
}
