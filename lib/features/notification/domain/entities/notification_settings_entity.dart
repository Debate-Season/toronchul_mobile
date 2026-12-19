import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_settings_entity.freezed.dart';

@freezed
class NotificationSettingsEntity with _$NotificationSettingsEntity {
  factory NotificationSettingsEntity({
    required bool chatNotificationEnabled,
    required bool soundEnabled,

    /// 1 = '새 채팅 메시지가 있습니다.', 2 = '닉네임: 메시지'
    required int previewLevel,
  }) = _NotificationSettingsEntity;
}
