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
    final regions = snapshot.docs
        .map(
          (document) =>
              SubRegion.fromMap({...document.data(), 'id': document.id}),
        )
        .toList(growable: false);
    final unique = <String, SubRegion>{};
    for (final region in regions) {
      final normalizedId = region.id.trim().toLowerCase();
      if (normalizedId.isNotEmpty) {
        unique.putIfAbsent(
          normalizedId,
          () => SubRegion(
            id: normalizedId,
            governorateId: governorateId.trim().toLowerCase(),
            nameAr: region.nameAr.trim(),
          ),
        );
      }
    }
    return unique.values.toList(growable: false);
  }
}
