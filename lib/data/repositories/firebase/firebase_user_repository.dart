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

  @override
  Future<void> updateRegion({
    required String userId,
    required String governorateId,
    required String subRegionId,
  }) => _firestore.collection('users').doc(userId).set({
    'governorateId': governorateId.trim().toLowerCase(),
    'subRegionId': subRegionId.trim().toLowerCase(),
    'regionId': subRegionId.trim().toLowerCase(),
  }, SetOptions(merge: true));

  @override
  Future<void> updateFcmToken(String userId, String token) =>
      _firestore.collection('users').doc(userId).set({
        'fcmToken': token,
        'fcmTokens': FieldValue.arrayUnion([token]),
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
}
