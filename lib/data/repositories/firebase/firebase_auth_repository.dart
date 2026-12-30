import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../models/app_user.dart';
import '../auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._firestore);

  static const _accountDomain = 'nashmy-jo.firebaseapp.com';
  static const _secondaryAppName = 'diwan-sub-admin-creation';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String _emailForUsername(String username) {
    final normalized = username.trim().toLowerCase();
    if (!RegExp(r'^[a-z0-9._-]{1,64}$').hasMatch(normalized)) {
      throw const FormatException('اسم المستخدم غير صالح');
    }
    return '$normalized@$_accountDomain';
  }

  @override
  Future<AppUser?> login(String username, String password) async {
    final email = _emailForUsername(username);
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) return null;

      final profile = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();
      if (!profile.exists) {
        await _auth.signOut();
        return null;
      }
      return AppUser.fromMap({...profile.data()!, 'id': profile.id});
    } on FirebaseAuthException catch (error) {
      if (const {
        'invalid-credential',
        'user-not-found',
        'wrong-password',
        'invalid-email',
      }.contains(error.code)) {
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<AppUser?> restoreSession() async {
    final firebaseUser = await _auth.authStateChanges().first;
    if (firebaseUser == null) return null;

    final profile = await _firestore.collection('users').doc(firebaseUser.uid).get();
    if (!profile.exists) {
      await _auth.signOut();
      return null;
    }
    return AppUser.fromMap({...profile.data()!, 'id': profile.id});
  }

  @override
  Future<AppUser> createSubAdmin({
    required String username,
    required String password,
    required String hallId,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();
    final email = _emailForUsername(normalizedUsername);
    final secondaryAuth = await _secondaryFirebaseAuth();
    try {
      final credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw StateError('تعذّر إنشاء حساب المسؤول الفرعي');
      }
      return AppUser(
        id: firebaseUser.uid,
        role: UserRole.subAdmin,
        hallId: hallId,
        username: normalizedUsername,
      );
    } on FirebaseAuthException catch (error) {
      if (error.code == 'email-already-in-use') {
        throw StateError('اسم المستخدم مستخدم مسبقًا');
      }
      rethrow;
    } finally {
      await secondaryAuth.signOut();
    }
  }

  Future<FirebaseAuth> _secondaryFirebaseAuth() async {
    FirebaseApp app;
    try {
      app = Firebase.app(_secondaryAppName);
    } on FirebaseException {
      app = await Firebase.initializeApp(
        name: _secondaryAppName,
        options: Firebase.app().options,
      );
    }
    return FirebaseAuth.instanceFor(app: app);
  }
}
