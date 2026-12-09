import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/sub_region.dart';
import '../sub_region_repository.dart';

class FirebaseSubRegionRepository implements SubRegionRepository {
  FirebaseSubRegionRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<List<SubRegion>> getSubRegions(String governorateId) async {
    final snapshot = await _firestore
        .collection('subRegions')
        .where('governorateId', isEqualTo: governorateId)
        .get();
    return snapshot.docs
        .map(
          (document) =>
              SubRegion.fromMap({...document.data(), 'id': document.id}),
        )
        .toList(growable: false);
  }
}
