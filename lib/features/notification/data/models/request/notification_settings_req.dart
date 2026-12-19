import 'package:debateseason_frontend_v1/features/notification/domain/entities/notification_settings_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_settings_req.g.dart';

@JsonSerializable()
class NotificationSettingsReq {
  final bool chatNotificationEnabled;
  final bool soundEnabled;
  final int previewLevel;

  NotificationSettingsReq({
    required this.chatNotificationEnabled,
    required this.soundEnabled,
    required this.previewLevel,
  });

  factory NotificationSettingsReq.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingsReqFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationSettingsReqToJson(this);

  factory NotificationSettingsReq.fromEntity(
    NotificationSettingsEntity entity,
  ) =>
      NotificationSettingsReq(
        chatNotificationEnabled: entity.chatNotificationEnabled,
        soundEnabled: entity.soundEnabled,
        previewLevel: entity.previewLevel,
      );
}
