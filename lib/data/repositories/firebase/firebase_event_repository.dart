import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/event.dart';
import '../event_repository.dart';

class FirebaseEventRepository implements EventRepository {
  FirebaseEventRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<List<DiwanEvent>> getEvents({String? hallId, bool? isActive}) async {
    Query<Map<String, dynamic>> query = _firestore.collection('events');
    if (hallId != null) query = query.where('hallId', isEqualTo: hallId);
    if (isActive != null) query = query.where('isActive', isEqualTo: isActive);
    final snapshot = await query.get();
    return snapshot.docs.map(_eventFromDocument).toList(growable: false);
  }

  @override
  Future<void> createEvent(DiwanEvent event) async {
    final hallSnapshot = await _firestore.collection('halls').doc(event.hallId).get();
    final hall = hallSnapshot.data();
    await _firestore.collection('events').doc(event.id).set({
        ...event.toMap(),
        if (hall?['governorateId'] is String)
          'governorateId': (hall!['governorateId'] as String).trim().toLowerCase(),
        if (hall?['subRegionId'] is String)
          'subRegionId': (hall!['subRegionId'] as String).trim().toLowerCase(),
        'startAt': Timestamp.fromDate(event.startAt),
        'endAt': Timestamp.fromDate(event.endAt),
      });
  }

  @override
  Future<void> finishEvent(String eventId, DateTime endedAt) => _firestore
      .collection('events')
      .doc(eventId)
      .update({'isActive': false, 'endAt': Timestamp.fromDate(endedAt)});

  DiwanEvent _eventFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    return DiwanEvent.fromMap({
      ...data,
      'id': document.id,
      'startAt': _dateString(data['startAt']),
      'endAt': _dateString(data['endAt']),
    });
  }

  String _dateString(Object? value) => switch (value) {
    Timestamp timestamp => timestamp.toDate().toIso8601String(),
    DateTime dateTime => dateTime.toIso8601String(),
    String text => text,
    _ => throw const FormatException('Invalid Firestore event date'),
  };
}
