import '../../fake/fake_sub_regions.dart';
import '../../models/sub_region.dart';
import '../sub_region_repository.dart';

class FakeSubRegionRepository implements SubRegionRepository {
  @override
  Future<List<SubRegion>> getSubRegions(String governorateId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return fakeSubRegions
        .where((region) => region.governorateId == governorateId)
        .toList(growable: false);
  }
}
