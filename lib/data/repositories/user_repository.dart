import '../models/app_user.dart';

abstract interface class UserRepository {
  Future<List<AppUser>> getUsers();

  Future<void> createUser(AppUser user);
}
