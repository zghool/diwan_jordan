import '../../fake/fake_governorates.dart';
import '../../models/governorate.dart';
import '../governorate_repository.dart';

class FakeGovernorateRepository implements GovernorateRepository {
  @override
  Future<List<Governorate>> getGovernorates() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return fakeGovernorates;
  }
}
