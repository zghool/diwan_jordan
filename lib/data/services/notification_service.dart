import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/widgets.dart';

import '../../core/router/app_router.dart';

NotificationService? activeNotificationService;

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {}

class NotificationService {
  NotificationService(this._messaging, this._firestore, this._auth);

  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  String? _userId;

  Future<void> initialize() async {
    await _localNotifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (response) =>
          _openPayload(response.payload),
    );
    const channel = AndroidNotificationChannel(
      'events',
      'فعاليات جديدة',
      description: 'إشعارات الفعاليات الجديدة في منطقتك',
      importance: Importance.high,
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    await _messaging.requestPermission(alert: true, badge: true, sound: true);
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(_openMessage);
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openMessage(initialMessage));
    }
    final launchDetails = await _localNotifications.getNotificationAppLaunchDetails();
    final launchPayload = launchDetails?.notificationResponse?.payload;
    if (launchDetails?.didNotificationLaunchApp == true && launchPayload != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openPayload(launchPayload));
    }
    _messaging.onRegistered.listen(_saveInstallationId);
  }

  Future<void> registerUser(
    String userId, {
    String? governorateId,
    String? subRegionId,
  }) async {
    _userId = userId;
    if (governorateId != null && subRegionId != null) {
      await updateRegion(
        governorateId: governorateId,
        subRegionId: subRegionId,
      );
    }
    final settings = await _messaging.getNotificationSettings();
    if (settings.authorizationStatus == AuthorizationStatus.notDetermined) {
      await _messaging.requestPermission(alert: true, badge: true, sound: true);
    }
    await _registerForNotifications();
  }

  Future<void> updateRegion({
    required String governorateId,
    required String subRegionId,
  }) async {
    final normalizedGovernorateId = governorateId.trim().toLowerCase();
    final normalizedSubRegionId = subRegionId.trim().toLowerCase();
    final userId = await _ensureUserId();
    await _firestore.collection('users').doc(userId).set({
      'governorateId': normalizedGovernorateId,
      'subRegionId': normalizedSubRegionId,
      'regionId': normalizedSubRegionId,
    }, SetOptions(merge: true));
  }

  Future<String> _ensureUserId() async {
    if (_userId != null) return _userId!;
    final currentUser = _auth.currentUser;
    if (currentUser != null) {
      // Never initialize an existing account as a guest. This path can be
      // reached from guest region selection while an admin is signed in.
      _userId = currentUser.uid;
      return currentUser.uid;
    }

    final user = (await _auth.signInAnonymously()).user;
    if (user == null) throw StateError('Unable to create notification user');
    _userId = user.uid;
    await _firestore.collection('users').doc(user.uid).set({
      'role': 'guest',
      'username': 'guest-${user.uid}',
      'isAnonymous': true,
    }, SetOptions(merge: true));
    await _registerForNotifications();
    return user.uid;
  }

  Future<void> _registerForNotifications() async {
    final registeredId = _messaging.onRegistered.first;
    await _messaging.register();
    await _saveInstallationId(await registeredId);
  }

  Future<void> _saveInstallationId(String installationId) async {
    final userId = _userId;
    if (userId == null) return;
    await _firestore.collection('users').doc(userId).set({
      'fcmInstallationId': installationId,
      'fcmInstallationIds': FieldValue.arrayUnion([installationId]),
      'fcmRegistrationUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final title = message.notification?.title ?? message.data['title'] ?? 'فعالية جديدة';
    final body = message.notification?.body ?? message.data['description'] ?? '';
    await _localNotifications.show(
      message.messageId.hashCode,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'events',
          'فعاليات جديدة',
          channelDescription: 'إشعارات الفعاليات الجديدة في منطقتك',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: jsonEncode(message.data),
    );
  }

  void _openMessage(RemoteMessage message) => _openPayload(jsonEncode(message.data));

  void _openPayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      final eventId = data['eventId'] as String?;
      if (eventId != null && eventId.isNotEmpty) {
        appRouter.go('/events/$eventId');
      }
    } on FormatException {
      return;
    }
  }
}
