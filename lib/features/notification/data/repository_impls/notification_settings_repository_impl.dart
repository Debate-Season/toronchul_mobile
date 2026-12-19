import 'package:debateseason_frontend_v1/features/notification/data/data_sources/notification_settings_data_source.dart';
import 'package:debateseason_frontend_v1/features/notification/data/models/request/notification_settings_req.dart';
import 'package:debateseason_frontend_v1/features/notification/domain/entities/chat_room_notification_entity.dart';
import 'package:debateseason_frontend_v1/features/notification/domain/entities/notification_settings_entity.dart';
import 'package:debateseason_frontend_v1/features/notification/domain/repositories/notification_settings_repository.dart';
import 'package:debateseason_frontend_v1/utils/base/base_res.dart';
import 'package:debateseason_frontend_v1/utils/base/ui_state.dart';
import 'package:debateseason_frontend_v1/utils/logger.dart';

class NotificationSettingsRepositoryImpl
    implements NotificationSettingsRepository {
  final NotificationSettingsDataSource dataSource;

  NotificationSettingsRepositoryImpl(this.dataSource);

  static const _errorMessage = '알림 설정을 처리하지 못했습니다. 잠시 후 다시 시도해주세요.';

  @override
  Future<UiState<NotificationSettingsEntity>> getSettings() =>
      _request(dataSource.getSettings, (res) => res.toEntity());

  @override
  Future<UiState<NotificationSettingsEntity>> putSettings({
    required NotificationSettingsEntity entity,
  }) =>
      _request(
        () => dataSource.putSettings(
          body: NotificationSettingsReq.fromEntity(entity),
        ),
        (res) => res.toEntity(),
      );

  @override
  Future<UiState<ChatRoomNotificationEntity>> getChatRoomSettings({
    required int chatRoomId,
  }) =>
      _request(
        () => dataSource.getChatRoomSettings(chatRoomId: chatRoomId),
        (res) => res.toEntity(),
      );

  @override
  Future<UiState<ChatRoomNotificationEntity>> putChatRoomSettings({
    required int chatRoomId,
    required bool enabled,
  }) =>
      _request(
        () => dataSource.putChatRoomSettings(
          chatRoomId: chatRoomId,
          enabled: enabled,
        ),
        (res) => res.toEntity(),
      );

  Future<UiState<E>> _request<R, E>(
    Future<BaseRes<R>> Function() call,
    E Function(R res) toEntity,
  ) async {
    try {
      final response = await call();
      if (response.status == 200) {
        return UiState.success(toEntity(response.data));
      }
      return UiState.failure(
        response.message.isEmpty ? _errorMessage : response.message,
      );
    } catch (e) {
      log.e('알림 설정 API 실패: $e');
      return UiState.failure(_errorMessage);
    }
  }
}
