import 'package:feature_notification/entities/notification_entity.dart';

/// Abstract repository interface for notifications
/// This defines the contract for notification data operations
abstract class NotificationRepository {
  /// Get all notifications for a user
  Future<List<NotificationEntity>> getNotifications(
    String odUserId, {
    int limit = 50,
  });

  /// Mark a single notification as read
  Future<void> markAsRead(String notificationId);

  /// Mark all notifications as read for a user
  Future<void> markAllAsRead(String odUserId);

  /// Delete a notification
  Future<void> deleteNotification(String notificationId);

  /// Get the count of unread notifications for a user
  Future<int> getUnreadCount(String odUserId);

  /// Watch the count of unread notifications for a user
  Stream<int> watchUnreadCount(String odUserId);

  /// Save a new notification
  Future<void> saveNotification(NotificationEntity notification);
}
