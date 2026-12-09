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
}
