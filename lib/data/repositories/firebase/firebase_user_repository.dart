import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/app_user.dart';
import '../user_repository.dart';

class FirebaseUserRepository implements UserRepository {
  FirebaseUserRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<List<AppUser>> getUsers() async {
    final snapshot = await _firestore.collection('users').get();
    return snapshot.docs
        .map(
          (document) =>
              AppUser.fromMap({...document.data(), 'id': document.id}),
        )
        .toList(growable: false);
  }

  @override
  Future<void> createUser(AppUser user) =>
      _firestore.collection('users').doc(user.id).set(user.toMap());
}
