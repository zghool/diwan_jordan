import '../../fake/fake_halls.dart';
import '../../models/hall.dart';
import '../hall_repository.dart';

class FakeHallRepository implements HallRepository {
  final List<Hall> _halls = [...fakeHalls];

  @override
  Future<List<Hall>> getHalls({
    String? governorateId,
    String? subRegionId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _halls
        .where(
          (hall) =>
              governorateId == null || hall.governorateId == governorateId,
        )
        .where((hall) => subRegionId == null || hall.subRegionId == subRegionId)
        .toList(growable: false);
  }

  @override
  Future<void> createHall(Hall hall) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (_halls.every((existing) => existing.id != hall.id)) {
      _halls.add(hall);
    }
  }

  @override
  Future<void> updateHall(Hall hall) async {
    final index = _halls.indexWhere((existing) => existing.id == hall.id);
    if (index >= 0) _halls[index] = hall;
  }

  @override
  Future<void> deleteHall(String hallId) async {
    _halls.removeWhere((hall) => hall.id == hallId);
  }
}
