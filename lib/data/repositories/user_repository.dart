import '../models/app_user.dart';

abstract interface class UserRepository {
  Future<List<AppUser>> getUsers();

  Future<void> createUser(AppUser user);

  Future<void> updateRegion({
    required String userId,
    required String governorateId,
    required String subRegionId,
  });

  Future<void> updateFcmToken(String userId, String token);
}
