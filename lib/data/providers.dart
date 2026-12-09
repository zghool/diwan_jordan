import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/app_user.dart';
import 'models/guest_region_selection.dart';
import 'models/governorate.dart';
import 'models/hall.dart';
import 'models/sub_region.dart';
import 'repositories/auth_repository.dart';
import 'repositories/event_repository.dart';
import 'repositories/fake/fake_auth_repository.dart';
import 'repositories/fake/fake_event_repository.dart';
import 'repositories/fake/fake_governorate_repository.dart';
import 'repositories/fake/fake_hall_repository.dart';
import 'repositories/fake/fake_sub_region_repository.dart';
import 'repositories/fake/fake_user_repository.dart';
import 'repositories/governorate_repository.dart';
import 'repositories/hall_repository.dart';
import 'repositories/android_guest_region_preferences_repository.dart';
import 'repositories/fake/fake_guest_region_preferences_repository.dart';
import 'repositories/guest_region_preferences_repository.dart';
import 'repositories/sub_region_repository.dart';
import 'repositories/user_repository.dart';

class CreatedHallsNotifier extends StateNotifier<List<Hall>> {
  CreatedHallsNotifier(this._repository) : super(const []);

  final HallRepository _repository;

  Future<void> addHall(Hall hall) async {
    await _repository.createHall(hall);
    state = [...state, hall];
  }
}

final createdHallsProvider =
    StateNotifierProvider<CreatedHallsNotifier, List<Hall>>(
      (ref) => CreatedHallsNotifier(ref.read(hallRepositoryProvider)),
    );

final governorateRepositoryProvider = Provider<GovernorateRepository>(
  (ref) => FakeGovernorateRepository(),
);
final subRegionRepositoryProvider = Provider<SubRegionRepository>(
  (ref) => FakeSubRegionRepository(),
);
final hallRepositoryProvider = Provider<HallRepository>(
  (ref) => FakeHallRepository(),
);
final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => FakeEventRepository(),
);
final fakeGuestRegionPreferencesRepositoryProvider =
    Provider<FakeGuestRegionPreferencesRepository>(
      (ref) => FakeGuestRegionPreferencesRepository(),
    );
final guestRegionPreferencesRepositoryProvider =
    Provider<GuestRegionPreferencesRepository>(
      (ref) => const AndroidGuestRegionPreferencesRepository(),
    );
final fakeUserRepositoryProvider = Provider<FakeUserRepository>(
  (ref) => FakeUserRepository(),
);
final userRepositoryProvider = Provider<UserRepository>(
  (ref) => ref.watch(fakeUserRepositoryProvider),
);
final fakeAuthRepositoryProvider = Provider<FakeAuthRepository>(
  (ref) => FakeAuthRepository(),
);
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ref.watch(fakeAuthRepositoryProvider),
);

final selectedGovernorateProvider = StateProvider<String?>((ref) => null);
final selectedSubRegionProvider = StateProvider<String?>((ref) => null);
final currentUserProvider = StateProvider<AppUser?>((ref) => null);
final createdSubAdminUsersProvider = StateProvider<List<AppUser>>((ref) => []);

final guestRegionSelectionProvider = FutureProvider<GuestRegionSelection?>(
  (ref) => ref.watch(guestRegionPreferencesRepositoryProvider).getSelection(),
);

final governoratesProvider = FutureProvider<List<Governorate>>(
  (ref) => ref.watch(governorateRepositoryProvider).getGovernorates(),
);
final subRegionsProvider = FutureProvider.family<List<SubRegion>, String>(
  (ref, governorateId) =>
      ref.watch(subRegionRepositoryProvider).getSubRegions(governorateId),
);
final hallsInSubRegionProvider = FutureProvider.family<List<Hall>, String>((
  ref,
  subRegionId,
) async {
  final hallRepository = ref.watch(hallRepositoryProvider);
  final createdHalls = ref.watch(createdHallsProvider);
  final savedHalls = await hallRepository.getHalls(subRegionId: subRegionId);
  final combined = [
    ...savedHalls,
    ...createdHalls.where((hall) => hall.subRegionId == subRegionId),
  ];
  return {for (final hall in combined) hall.id: hall}.values.toList();
});
final hallByIdProvider = FutureProvider.family<Hall?, String>((
  ref,
  hallId,
) async {
  final createdHalls = ref.watch(createdHallsProvider);
  final hallRepository = ref.watch(hallRepositoryProvider);
  for (final hall in createdHalls) {
    if (hall.id == hallId) return hall;
  }
  final halls = await hallRepository.getHalls();
  for (final hall in halls) {
    if (hall.id == hallId) return hall;
  }
  return null;
});
