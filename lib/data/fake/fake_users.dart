// FAKE DATA — replace with Firebase implementation later. Keep method signatures identical.
import '../models/app_user.dart';

class FakeUserCredential {
  const FakeUserCredential({required this.user, required this.password});

  final AppUser user;
  final String password;
}

const List<FakeUserCredential> fakeUserCredentials = [
  FakeUserCredential(
    user: AppUser(
      id: 'main-admin',
      role: UserRole.mainAdmin,
      username: 'admin',
    ),
    password: '123456',
  ),
  FakeUserCredential(
    user: AppUser(
      id: 'sub-admin-1',
      role: UserRole.subAdmin,
      hallId: 'diwan-anjara',
      username: 'sub1',
    ),
    password: '123456',
  ),
];

const List<AppUser> fakeUsers = [
  AppUser(id: 'main-admin', role: UserRole.mainAdmin, username: 'admin'),
  AppUser(
    id: 'sub-admin-1',
    role: UserRole.subAdmin,
    hallId: 'diwan-anjara',
    username: 'sub1',
  ),
];
