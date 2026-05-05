import 'package:feature_notification/enums/notification_type.dart';

/// Domain entity for notifications
/// This is a plain Dart class (NOT Freezed) representing the core domain object
class NotificationEntity {
  final String id;
  final String odUserId;
  final NotificationType type;
  final String title;
  final String body;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final bool isRead;
  final String? deepLink;

  const NotificationEntity({
    required this.id,
    required this.odUserId,
    required this.type,
    required this.title,
    required this.body,
    this.metadata,
    required this.createdAt,
    required this.isRead,
    this.deepLink,
  });

  NotificationEntity copyWith({
    String? id,
    String? odUserId,
    NotificationType? type,
    String? title,
    String? body,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    bool? isRead,
    String? deepLink,
  }) {
    return NotificationEntity(
      id: id ?? this.id,
      odUserId: odUserId ?? this.odUserId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      deepLink: deepLink ?? this.deepLink,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationEntity &&
        other.id == id &&
        other.odUserId == odUserId &&
        other.type == type &&
        other.title == title &&
        other.body == body &&
        other.metadata == metadata &&
        other.createdAt == createdAt &&
        other.isRead == isRead &&
        other.deepLink == deepLink;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      odUserId,
      type,
      title,
      body,
      metadata,
      createdAt,
      isRead,
      deepLink,
    );
  }

  @override
  String toString() {
    return 'NotificationEntity(id: $id, odUserId: $odUserId, type: $type, '
        'title: $title, body: $body, metadata: $metadata, '
        'createdAt: $createdAt, isRead: $isRead, deepLink: $deepLink)';
  }
}
