import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/hall.dart';
import '../hall_repository.dart';

class FirebaseHallRepository implements HallRepository {
  FirebaseHallRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<List<Hall>> getHalls({
    String? governorateId,
    String? subRegionId,
  }) async {
    Query<Map<String, dynamic>> query = _firestore.collection('halls');
    if (governorateId != null) {
      query = query.where('governorateId', isEqualTo: governorateId);
    }
    if (subRegionId != null) {
      query = query.where('subRegionId', isEqualTo: subRegionId);
    }
    final snapshot = await query.get();
    return snapshot.docs
        .map(
          (document) => Hall.fromMap({...document.data(), 'id': document.id}),
        )
        .toList(growable: false);
  }

  @override
  Future<void> createHall(Hall hall) =>
      _firestore.collection('halls').doc(hall.id).set(hall.toMap());

  @override
  Future<void> updateHall(Hall hall) =>
      _firestore.collection('halls').doc(hall.id).set(hall.toMap());

  @override
  Future<void> deleteHall(String hallId) async {
    final hallReference = _firestore.collection('halls').doc(hallId);
    final hallSnapshot = await hallReference.get();
    final subAdminId = hallSnapshot.data()?['subAdminId'] as String?;
    final eventSnapshot = await _firestore
        .collection('events')
        .where('hallId', isEqualTo: hallId)
        .get();

    for (var start = 0; start < eventSnapshot.docs.length; start += 450) {
      final batch = _firestore.batch();
      final end = (start + 450).clamp(0, eventSnapshot.docs.length).toInt();
      for (final event in eventSnapshot.docs.sublist(start, end)) {
        batch.delete(event.reference);
      }
      await batch.commit();
    }

    final batch = _firestore.batch();
    if (subAdminId != null && subAdminId.isNotEmpty) {
      batch.delete(_firestore.collection('users').doc(subAdminId));
    }
    batch.delete(hallReference);
    await batch.commit();
  }
}
