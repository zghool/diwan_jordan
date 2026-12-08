import '../../fake/fake_events.dart';
import '../../models/event.dart';
import '../event_repository.dart';

class FakeEventRepository implements EventRepository {
  final List<DiwanEvent> _events = [...fakeEvents];

  @override
  Future<List<DiwanEvent>> getEvents({String? hallId, bool? isActive}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _events
        .where((event) => hallId == null || event.hallId == hallId)
        .where((event) => isActive == null || event.isActive == isActive)
        .toList(growable: false);
  }

  @override
  Future<void> createEvent(DiwanEvent event) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (_events.every((existing) => existing.id != event.id)) {
      _events.add(event);
    }
  }

  @override
  Future<void> finishEvent(String eventId, DateTime endedAt) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final index = _events.indexWhere((event) => event.id == eventId);
    if (index == -1) return;
    _events[index] = _events[index].copyWith(isActive: false, endAt: endedAt);
  }
}
