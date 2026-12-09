import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/governorate.dart';
import '../governorate_repository.dart';

class FirebaseGovernorateRepository implements GovernorateRepository {
  FirebaseGovernorateRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<List<Governorate>> getGovernorates() async {
    final snapshot = await _firestore.collection('governorates').get();
    return snapshot.docs
        .map(
          (document) =>
              Governorate.fromMap({...document.data(), 'id': document.id}),
        )
        .toList(growable: false);
  }
}
