import 'package:debateseason_frontend_v1/features/notification/domain/entities/chat_room_notification_entity.dart';
import 'package:debateseason_frontend_v1/features/notification/domain/entities/notification_settings_entity.dart';
import 'package:debateseason_frontend_v1/utils/base/ui_state.dart';

abstract class NotificationSettingsRepository {
  Future<UiState<NotificationSettingsEntity>> getSettings();

  Future<UiState<NotificationSettingsEntity>> putSettings({
    required NotificationSettingsEntity entity,
  });

  Future<UiState<ChatRoomNotificationEntity>> getChatRoomSettings({
    required int chatRoomId,
  });

  Future<UiState<ChatRoomNotificationEntity>> putChatRoomSettings({
    required int chatRoomId,
    required bool enabled,
  });
}
