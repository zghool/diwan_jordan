import '../models/app_user.dart';

abstract interface class AuthRepository {
  Future<AppUser?> login(String username, String password);

  Future<AppUser?> restoreSession();

  Future<void> signOut();

  Future<AppUser> createSubAdmin({
    required String username,
    required String password,
    required String hallId,
  });
}
