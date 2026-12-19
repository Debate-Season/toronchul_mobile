import 'package:debateseason_frontend_v1/features/notification/domain/entities/notification_settings_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_settings_res.g.dart';

@JsonSerializable()
class NotificationSettingsRes {
  final bool chatNotificationEnabled;
  final bool soundEnabled;
  final int previewLevel;

  NotificationSettingsRes({
    required this.chatNotificationEnabled,
    required this.soundEnabled,
    required this.previewLevel,
  });

  factory NotificationSettingsRes.fromJson(Map<String, dynamic> json) =>
      _$NotificationSettingsResFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationSettingsResToJson(this);

  NotificationSettingsEntity toEntity() => NotificationSettingsEntity(
        chatNotificationEnabled: chatNotificationEnabled,
        soundEnabled: soundEnabled,
        previewLevel: previewLevel,
      );
}
