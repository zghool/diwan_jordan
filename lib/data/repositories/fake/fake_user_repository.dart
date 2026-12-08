import '../../fake/fake_users.dart';
import '../../models/app_user.dart';
import '../user_repository.dart';

class FakeUserRepository implements UserRepository {
  final List<AppUser> _users = [...fakeUsers];

  void addUser(AppUser user) {
    if (_users.any((existing) => existing.id == user.id)) return;
    _users.add(user);
  }

  @override
  Future<List<AppUser>> getUsers() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_users);
  }

  @override
  Future<void> createUser(AppUser user) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (_users.every((existing) => existing.id != user.id)) {
      _users.add(user);
    }
  }
}
