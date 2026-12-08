import '../models/sub_region.dart';

abstract interface class SubRegionRepository {
  Future<List<SubRegion>> getSubRegions(String governorateId);
}
