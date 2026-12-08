import '../models/event.dart';

abstract interface class EventRepository {
  Future<List<DiwanEvent>> getEvents({String? hallId, bool? isActive});

  Future<void> createEvent(DiwanEvent event);

  Future<void> finishEvent(String eventId, DateTime endedAt);
}
