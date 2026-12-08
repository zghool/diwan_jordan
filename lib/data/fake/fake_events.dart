// FAKE DATA — replace with Firebase implementation later. Keep method signatures identical.
import '../models/event.dart';

final List<DiwanEvent> fakeEvents = [
  DiwanEvent(
    id: 'event-death-anjara',
    hallId: 'diwan-anjara',
    type: DiwanEventType.death,
    startAt: DateTime.utc(2026, 12, 8, 8),
    endAt: DateTime.utc(2026, 12, 10, 22),
    isActive: true,
    notes: 'بيت عزاء المرحوم بإذن الله محمود العتوم',
    createdBy: 'sub1',
  ),
  DiwanEvent(
    id: 'event-party-kufranjah',
    hallId: 'diwan-kufranjah',
    type: DiwanEventType.party,
    startAt: DateTime.utc(2026, 11, 20, 17),
    endAt: DateTime.utc(2026, 11, 20, 22),
    isActive: false,
    notes: 'حفل زفاف عائلة العنانزة',
    createdBy: 'admin',
  ),
];
