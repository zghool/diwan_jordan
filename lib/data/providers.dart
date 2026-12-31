import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'models/app_user.dart';
import 'models/guest_region_selection.dart';
import 'models/governorate.dart';
import 'models/hall.dart';
import 'models/sub_region.dart';
import 'models/service_worker.dart';
import 'repositories/auth_repository.dart';
import 'repositories/firebase/firebase_auth_repository.dart';
import 'repositories/firebase/firebase_event_repository.dart';
import 'repositories/firebase/firebase_governorate_repository.dart';
import 'repositories/firebase/firebase_hall_repository.dart';
import 'repositories/firebase/firebase_sub_region_repository.dart';
import 'repositories/firebase/firebase_user_repository.dart';
import 'repositories/firebase/firebase_service_worker_repository.dart';
import 'repositories/event_repository.dart';
import 'repositories/governorate_repository.dart';
import 'repositories/hall_repository.dart';
import 'repositories/fake/fake_guest_region_preferences_repository.dart';
import 'repositories/guest_region_preferences_repository.dart';
import 'repositories/android_guest_region_preferences_repository.dart';
import 'repositories/sub_region_repository.dart';
import 'repositories/user_repository.dart';
import 'repositories/service_worker_repository.dart';
import 'repositories/firebase/firebase_initial_data_repository.dart';
import 'repositories/initial_data_repository.dart';
import 'services/notification_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class CreatedHallsNotifier extends StateNotifier<List<Hall>> {
  CreatedHallsNotifier(this._repository) : super(const []);

  final HallRepository _repository;

  Future<void> addHall(Hall hall) async {
    await _repository.createHall(hall);
    state = [...state, hall];
  }

  Future<void> updateHall(Hall hall) async {
    await _repository.updateHall(hall);
    state = [
      for (final existing in state)
        if (existing.id == hall.id) hall else existing,
    ];
  }

  Future<void> deleteHall(String hallId) async {
    await _repository.deleteHall(hallId);
    state = state.where((hall) => hall.id != hallId).toList(growable: false);
  }
}

final createdHallsProvider =
    StateNotifierProvider<CreatedHallsNotifier, List<Hall>>(
      (ref) => CreatedHallsNotifier(ref.read(hallRepositoryProvider)),
    );

final firebaseFirestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);
final notificationServiceProvider = Provider<NotificationService>(
  (ref) => activeNotificationService ?? NotificationService(
    FirebaseMessaging.instance,
    ref.watch(firebaseFirestoreProvider),
    ref.watch(firebaseAuthProvider),
  ),
);
final governorateRepositoryProvider = Provider<GovernorateRepository>(
  (ref) => FirebaseGovernorateRepository(ref.watch(firebaseFirestoreProvider)),
);
final subRegionRepositoryProvider = Provider<SubRegionRepository>(
  (ref) => FirebaseSubRegionRepository(ref.watch(firebaseFirestoreProvider)),
);
final hallRepositoryProvider = Provider<HallRepository>(
  (ref) => FirebaseHallRepository(ref.watch(firebaseFirestoreProvider)),
);
final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => FirebaseEventRepository(ref.watch(firebaseFirestoreProvider)),
);
final initialDataRepositoryProvider = Provider<InitialDataRepository>(
  (ref) => FirebaseInitialDataRepository(ref.watch(firebaseFirestoreProvider)),
);
final fakeGuestRegionPreferencesRepositoryProvider =
    Provider<FakeGuestRegionPreferencesRepository>(
      (ref) => FakeGuestRegionPreferencesRepository(),
    );
final guestRegionPreferencesRepositoryProvider =
    Provider<GuestRegionPreferencesRepository>(
      (ref) => const AndroidGuestRegionPreferencesRepository(),
    );
final userRepositoryProvider = Provider<UserRepository>(
  (ref) => FirebaseUserRepository(ref.watch(firebaseFirestoreProvider)),
);
final serviceWorkerRepositoryProvider = Provider<ServiceWorkerRepository>(
  (ref) => FirebaseServiceWorkerRepository(ref.watch(firebaseFirestoreProvider)),
);
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(firebaseFirestoreProvider),
  ),
);

final selectedGovernorateProvider = StateProvider<String?>((ref) => null);
final selectedSubRegionProvider = StateProvider<String?>((ref) => null);
final currentUserProvider = StateProvider<AppUser?>((ref) => null);
final workersProvider = FutureProvider<List<ServiceWorker>>(
  (ref) => ref.watch(serviceWorkerRepositoryProvider).getWorkers(),
);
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
