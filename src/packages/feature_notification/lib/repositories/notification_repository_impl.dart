import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:feature_notification/entities/notification_entity.dart';
import 'package:feature_notification/models/notification_model.dart';
import 'package:feature_notification/repositories/notification_repository.dart';

/// Firestore implementation of NotificationRepository
class NotificationRepositoryImpl implements NotificationRepository {
  final FirebaseFirestore _firestore;
  final FirebaseMessaging _messaging;

  NotificationRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseMessaging? messaging,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _messaging = messaging ?? FirebaseMessaging.instance;

  /// Get the notifications collection reference
  CollectionReference<NotificationModel> get _notificationsRef {
    return _firestore
        .collection('notifications')
        .withConverter<NotificationModel>(
          fromFirestore: (snapshot, _) =>
              NotificationModel.fromJson(snapshot.data()!),
          toFirestore: (model, _) => model.toJson(),
        );
  }

  @override
  Future<List<NotificationEntity>> getNotifications(
    String odUserId, {
    int limit = 50,
  }) async {
    final querySnapshot = await _notificationsRef
        .where('odUserId', isEqualTo: odUserId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    return querySnapshot.docs.map((doc) => doc.data().toEntity()).toList();
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    await _notificationsRef.doc(notificationId).update({'isRead': true});
  }

  @override
  Future<void> markAllAsRead(String odUserId) async {
    final batch = _firestore.batch();

    final querySnapshot = await _notificationsRef
        .where('odUserId', isEqualTo: odUserId)
        .where('isRead', isEqualTo: false)
        .get();

    for (final doc in querySnapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    await batch.commit();
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    await _notificationsRef.doc(notificationId).delete();
  }

  @override
  Future<int> getUnreadCount(String odUserId) async {
    final querySnapshot = await _notificationsRef
        .where('odUserId', isEqualTo: odUserId)
        .where('isRead', isEqualTo: false)
        .count()
        .get();

    return querySnapshot.count ?? 0;
  }

  @override
  Stream<int> watchUnreadCount(String odUserId) {
    return _notificationsRef
        .where('odUserId', isEqualTo: odUserId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.size);
  }

  @override
  Future<void> saveNotification(NotificationEntity notification) async {
    final model = NotificationModel.fromEntity(notification);
    await _notificationsRef.doc(notification.id).set(model);
  }

  /// Get the FCM token for this device
  Future<String?> getFcmToken() async {
    return _messaging.getToken();
  }

  /// Request notification permission
  Future<NotificationSettings> requestPermission() async {
    return _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
  }
}
