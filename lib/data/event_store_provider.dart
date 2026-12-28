import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/event.dart';
import 'repositories/event_repository.dart';
import 'providers.dart';

class EventStoreNotifier extends StateNotifier<List<DiwanEvent>> {
  EventStoreNotifier(this._repository) : super(const []);

  final EventRepository _repository;
  bool loadFailed = false;

  Future<void> load() async {
    try {
      final loadedEvents = await _repository.getEvents();
      final eventsById = {for (final event in loadedEvents) event.id: event};
      // Keep events added while the initial Firestore read was in flight.
      for (final event in state) {
        eventsById[event.id] = event;
      }
      state = eventsById.values.toList(growable: false);
    } catch (_) {
      loadFailed = true;
    }
  }

  Future<void> addEvent(DiwanEvent event) async {
    await _repository.createEvent(event);
    state = [...state, event];
  }

  Future<void> finishEvent(String eventId, {DateTime? endedAt}) async {
    // TODO(cloud-functions): trigger event notifications when ending an event.
    final endTime = endedAt ?? DateTime.now();
    await _repository.finishEvent(eventId, endTime);
    state = [
      for (final event in state)
        if (event.id == eventId)
          event.copyWith(isActive: false, endAt: endTime)
        else
          event,
    ];
  }
}

final eventStoreLoadedProvider = StateProvider<bool>((ref) => false);
final eventStoreFailedProvider = StateProvider<bool>((ref) => false);

final eventStoreProvider =
    StateNotifierProvider<EventStoreNotifier, List<DiwanEvent>>((ref) {
      final notifier = EventStoreNotifier(ref.read(eventRepositoryProvider));
      notifier.load().whenComplete(() {
        ref.read(eventStoreFailedProvider.notifier).state = notifier.loadFailed;
        ref.read(eventStoreLoadedProvider.notifier).state = true;
      });
      return notifier;
    });

final activeEventsForHallProvider = Provider.family<List<DiwanEvent>, String>(
  (ref, hallId) => ref
      .watch(eventStoreProvider)
      .where((event) => event.hallId == hallId && event.isActive)
      .toList(growable: false),
);
