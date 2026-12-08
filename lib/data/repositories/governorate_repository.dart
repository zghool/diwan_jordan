import '../models/governorate.dart';

abstract interface class GovernorateRepository {
  Future<List<Governorate>> getGovernorates();
}
