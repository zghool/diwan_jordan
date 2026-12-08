import '../../fake/fake_users.dart';
import '../../models/app_user.dart';
import '../auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  final List<FakeUserCredential> _credentials = [...fakeUserCredentials];

  @override
  Future<AppUser> createSubAdmin({
    required String username,
    required String password,
    required String hallId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (_credentials.any((item) => item.user.username == username)) {
      throw StateError('اسم المستخدم مستخدم مسبقًا');
    }
    final user = AppUser(
      id: 'sub-${DateTime.now().microsecondsSinceEpoch}',
      role: UserRole.subAdmin,
      hallId: hallId,
      username: username,
    );
    _credentials.add(FakeUserCredential(user: user, password: password));
    return user;
  }

  @override
  Future<AppUser?> login(String username, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    for (final credential in _credentials) {
      if (credential.user.username == username &&
          credential.password == password) {
        return credential.user;
      }
    }
    return null;
  }
}
