import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:feature_notification/entities/notification_entity.dart';
import 'package:feature_notification/enums/notification_type.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

@freezed
@JsonSerializable()
class NotificationModel with _$NotificationModel {
  const NotificationModel._();

  const factory NotificationModel({
    required String id,
    required String odUserId,
    required String type,
    required String title,
    required String body,
    Map<String, dynamic>? metadata,
    required DateTime createdAt,
    required bool isRead,
    String? deepLink,
  }) = _NotificationModel;

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);

  /// Convert from domain entity to model
  factory NotificationModel.fromEntity(NotificationEntity entity) {
    return NotificationModel(
      id: entity.id,
      odUserId: entity.odUserId,
      type: entity.type.name,
      title: entity.title,
      body: entity.body,
      metadata: entity.metadata,
      createdAt: entity.createdAt,
      isRead: entity.isRead,
      deepLink: entity.deepLink,
    );
  }

  /// Convert to domain entity
  NotificationEntity toEntity() {
    return NotificationEntity(
      id: id,
      odUserId: odUserId,
      type: NotificationType.values.firstWhere(
        (e) => e.name == type,
        orElse: () => NotificationType.systemAnnouncement,
      ),
      title: title,
      body: body,
      metadata: metadata,
      createdAt: createdAt,
      isRead: isRead,
      deepLink: deepLink,
    );
  }
}
