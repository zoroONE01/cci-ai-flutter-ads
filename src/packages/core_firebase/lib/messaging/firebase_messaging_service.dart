import 'dart:async';

import 'package:core/utils/logger.dart';
import 'package:firebase_messaging/firebase_messaging.dart' as fb_messaging;

/// Firebase messaging service
///
/// Provides push notification functionality
class FirebaseMessagingService {
  FirebaseMessagingService({fb_messaging.FirebaseMessaging? messaging})
      : _messaging = messaging ?? fb_messaging.FirebaseMessaging.instance;
  final fb_messaging.FirebaseMessaging _messaging;

  /// Initialize messaging
  Future<void> initialize({
    required Future<void> Function(fb_messaging.RemoteMessage)
        onBackgroundMessage,
  }) async {
    // Request permission
    await requestPermission();

    // Handle background messages
    fb_messaging.FirebaseMessaging.onBackgroundMessage(onBackgroundMessage);

    logger.info('Firebase Messaging initialized');
  }

  /// Request notification permission
  Future<fb_messaging.NotificationSettings> requestPermission({
    bool alert = true,
    bool announcement = false,
    bool badge = true,
    bool carPlay = false,
    bool criticalAlert = false,
    bool provisional = false,
    bool sound = true,
  }) async {
    try {
      final settings = await _messaging.requestPermission(
        alert: alert,
        announcement: announcement,
        badge: badge,
        carPlay: carPlay,
        criticalAlert: criticalAlert,
        provisional: provisional,
        sound: sound,
      );
      logger.debug(
        'Notification permission status: ${settings.authorizationStatus}',
      );
      return settings;
    } on Exception catch (e) {
      logger.error('Failed to request permission', e);
      rethrow;
    }
  }

  /// Get notification settings
  Future<fb_messaging.NotificationSettings> getNotificationSettings() async {
    try {
      return await _messaging.getNotificationSettings();
    } on Exception catch (e) {
      logger.error('Failed to get notification settings', e);
      rethrow;
    }
  }

  /// Get FCM token
  Future<String?> getToken({String? vapidKey}) async {
    try {
      final token = await _messaging.getToken(vapidKey: vapidKey);
      logger.debug('FCM Token: $token');
      return token;
    } on Exception catch (e) {
      logger.error('Failed to get FCM token', e);
      return null;
    }
  }

  /// Delete FCM token
  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
      logger.debug('FCM token deleted');
    } on Exception catch (e) {
      logger.error('Failed to delete FCM token', e);
    }
  }

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      logger.debug('Subscribed to topic: $topic');
    } on Exception catch (e) {
      logger.error('Failed to subscribe to topic: $topic', e);
    }
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      logger.debug('Unsubscribed from topic: $topic');
    } on Exception catch (e) {
      logger.error('Failed to unsubscribe from topic: $topic', e);
    }
  }

  /// Get initial message (app opened from terminated state)
  Future<fb_messaging.RemoteMessage?> getInitialMessage() async {
    try {
      return await _messaging.getInitialMessage();
    } on Exception catch (e) {
      logger.error('Failed to get initial message', e);
      return null;
    }
  }

  /// Listen to foreground messages
  Stream<fb_messaging.RemoteMessage> get onMessage =>
      fb_messaging.FirebaseMessaging.onMessage;

  /// Listen to messages when app is in background but opened
  Stream<fb_messaging.RemoteMessage> get onMessageOpenedApp =>
      fb_messaging.FirebaseMessaging.onMessageOpenedApp;

  /// Listen to token refresh
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  /// Set foreground notification presentation options (iOS)
  Future<void> setForegroundNotificationPresentationOptions({
    bool alert = true,
    bool badge = true,
    bool sound = true,
  }) async {
    try {
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: alert,
        badge: badge,
        sound: sound,
      );
      logger.debug('Foreground notification options set');
    } on Exception catch (e) {
      logger.error('Failed to set foreground notification options', e);
    }
  }

  /// Set auto-initialization enabled
  Future<void> setAutoInitEnabled({required bool enabled}) async {
    try {
      await _messaging.setAutoInitEnabled(enabled);
      logger.debug('Auto-initialization enabled: $enabled');
    } on Exception catch (e) {
      logger.error('Failed to set auto-initialization', e);
    }
  }

  /// Check if auto-initialization is enabled
  bool isAutoInitEnabled() {
    try {
      return _messaging.isAutoInitEnabled;
    } on Exception catch (e) {
      logger.error('Failed to check auto-initialization status', e);
      return false;
    }
  }

  /// Get APNS token (iOS only)
  Future<String?> getAPNSToken() async {
    try {
      return await _messaging.getAPNSToken();
    } on Exception catch (e) {
      logger.error('Failed to get APNS token', e);
      return null;
    }
  }
}
