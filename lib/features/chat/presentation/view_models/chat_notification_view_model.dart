import 'package:debateseason_frontend_v1/core/services/fcm_service.dart';
import 'package:debateseason_frontend_v1/features/notification/domain/entities/notification_settings_entity.dart';
import 'package:debateseason_frontend_v1/features/notification/domain/repositories/notification_settings_repository.dart';
import 'package:debateseason_frontend_v1/utils/base/ui_state.dart';
import 'package:debateseason_frontend_v1/utils/de_snack_bar.dart';
import 'package:get/get.dart';

/// 채팅방 더보기 바텀시트의 '토론방 알림' 상태
class ChatNotificationViewModel extends GetxController {
  late final NotificationSettingsRepository _repository;

  final _roomEnabled = Rx<UiState<bool>>(const UiState.loading());

  /// 기기 알림과 앱 알림(알림 허용)이 모두 켜져 있는지
  final _isAppNotificationOn = true.obs;

  UiState<bool> get roomEnabled => _roomEnabled.value;

  bool get isAppNotificationOn => _isAppNotificationOn.value;

  @override
  void onInit() {
    super.onInit();
    _repository = Get.find<NotificationSettingsRepository>();
  }

  /// 바텀시트를 열 때마다 호출해 최신 상태를 불러온다.
  Future<void> load(int chatRoomId) async {
    _roomEnabled.value = const UiState.loading();

    final systemFuture = FcmService().isSystemNotificationEnabled();
    final settings = await _repository.getSettings();
    final isSystemOn = await systemFuture;
    // 전체 설정을 못 불러오면 켜진 것으로 보고 방 설정을 보여준다
    final isGlobalOn = settings is Success<NotificationSettingsEntity>
        ? settings.data.chatNotificationEnabled
        : true;
    _isAppNotificationOn.value = isSystemOn && isGlobalOn;
    if (!_isAppNotificationOn.value) return;

    final room = await _repository.getChatRoomSettings(chatRoomId: chatRoomId);
    _roomEnabled.value = room.when(
      loading: () => const UiState.loading(),
      success: (r) => UiState.success(r.notificationEnabled),
      failure: (message) => UiState.failure(message),
    );
  }

  /// 화면을 먼저 바꾸고, 서버 저장에 실패하면 원래 값으로 되돌린다.
  Future<void> setRoomEnabled(int chatRoomId, bool enabled) async {
    final previous = _roomEnabled.value;
    _roomEnabled.value = UiState.success(enabled);

    final result = await _repository.putChatRoomSettings(
      chatRoomId: chatRoomId,
      enabled: enabled,
    );
    result.when(
      loading: () {},
      success: (r) => _roomEnabled.value = UiState.success(r.notificationEnabled),
      failure: (message) {
        _roomEnabled.value = previous;
        deSnackBar(message);
      },
    );
  }
}
