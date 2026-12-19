import 'package:app_settings/app_settings.dart';
import 'package:debateseason_frontend_v1/core/services/fcm_service.dart';
import 'package:debateseason_frontend_v1/core/services/shared_preferences_service.dart';
import 'package:debateseason_frontend_v1/features/notification/domain/entities/notification_settings_entity.dart';
import 'package:debateseason_frontend_v1/features/notification/domain/repositories/notification_settings_repository.dart';
import 'package:debateseason_frontend_v1/features/notification/notification_constants.dart';
import 'package:debateseason_frontend_v1/utils/base/ui_state.dart';
import 'package:debateseason_frontend_v1/utils/de_snack_bar.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class NotificationSettingsViewModel extends GetxController
    with WidgetsBindingObserver {
  late final NotificationSettingsRepository _repository;
  final _prefs = SharedPreferencesService();

  final _settings =
      Rx<UiState<NotificationSettingsEntity>>(const UiState.loading());
  final _isSystemEnabled = true.obs;
  final _isForegroundEnabled = true.obs;

  UiState<NotificationSettingsEntity> get settings => _settings.value;

  bool get isSystemEnabled => _isSystemEnabled.value;

  bool get isForegroundEnabled => _isForegroundEnabled.value;

  @override
  void onInit() {
    super.onInit();
    _repository = Get.find<NotificationSettingsRepository>();
    WidgetsBinding.instance.addObserver(this);
    _isForegroundEnabled.value = _prefs.getForegroundNotificationEnabled();
    refreshSystemStatus();
    getSettings();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  /// 시스템 설정에서 돌아왔을 때 기기 알림 상태를 다시 확인
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refreshSystemStatus();
  }

  Future<void> refreshSystemStatus() async {
    _isSystemEnabled.value = await FcmService().isSystemNotificationEnabled();
  }

  Future<void> getSettings() async {
    _settings.value = await _repository.getSettings();
  }

  void openSystemSettings() =>
      AppSettings.openAppSettings(type: AppSettingsType.notification);

  Future<void> setForegroundEnabled(bool enabled) async {
    _isForegroundEnabled.value = enabled;
    await _prefs.setForegroundNotificationEnabled(enabled);
  }

  Future<void> setChatNotificationEnabled(bool enabled) =>
      _updateSettings((s) => s.copyWith(chatNotificationEnabled: enabled));

  Future<void> setPreviewEnabled(bool enabled) => _updateSettings(
        (s) => s.copyWith(
          previewLevel: enabled
              ? NotificationConstants.PREVIEW_LEVEL_FULL
              : NotificationConstants.PREVIEW_LEVEL_HIDDEN,
        ),
      );

  /// 화면을 먼저 바꾸고, 서버 저장에 실패하면 원래 값으로 되돌린다.
  Future<void> _updateSettings(
    NotificationSettingsEntity Function(NotificationSettingsEntity) update,
  ) async {
    final current = _settings.value;
    if (current is! Success<NotificationSettingsEntity>) return;

    final previous = current.data;
    _settings.value = UiState.success(update(previous));

    final result = await _repository.putSettings(entity: update(previous));
    result.when(
      loading: () {},
      success: (saved) => _settings.value = UiState.success(saved),
      failure: (message) {
        _settings.value = UiState.success(previous);
        deSnackBar(message);
      },
    );
  }
}
