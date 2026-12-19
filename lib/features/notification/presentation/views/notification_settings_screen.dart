import 'package:debateseason_frontend_v1/core/constants/de_colors.dart';
import 'package:debateseason_frontend_v1/core/constants/de_fonts.dart';
import 'package:debateseason_frontend_v1/core/constants/de_gaps.dart';
import 'package:debateseason_frontend_v1/features/notification/domain/entities/notification_settings_entity.dart';
import 'package:debateseason_frontend_v1/features/notification/notification_constants.dart';
import 'package:debateseason_frontend_v1/features/notification/presentation/view_models/notification_settings_view_model.dart';
import 'package:debateseason_frontend_v1/features/notification/presentation/widgets/system_notification_off_banner.dart';
import 'package:debateseason_frontend_v1/widgets/import_de.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationSettingsScreen extends GetView<NotificationSettingsViewModel> {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DeScaffold(
      appBar: DeAppBar(
        title: DeText(
          NotificationConstants.SETTINGS_TITLE,
          style: DeFonts.header20B,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Obx(
          () => controller.settings.when(
            loading: () => const Center(child: DeProgressIndicator()),
            success: _toggles,
            failure: (message) => Center(
              child: DeText(
                message,
                style: DeFonts.body16Sb.copyWith(color: DeColors.red),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _toggles(NotificationSettingsEntity settings) {
    final isSystemEnabled = controller.isSystemEnabled;
    // 알림 허용을 꺼도 나머지 설정 값은 유지한 채 비활성화
    final isSubEnabled = isSystemEnabled && settings.chatNotificationEnabled;

    return Column(
      children: [
        if (!isSystemEnabled) ...[
          SystemNotificationOffBanner(onTap: controller.openSystemSettings),
          DeGaps.v12,
        ],
        DeToggleTile(
          title: NotificationConstants.ALLOW_TITLE,
          value: settings.chatNotificationEnabled,
          onChanged: controller.setChatNotificationEnabled,
          isEnabled: isSystemEnabled,
          isCard: true,
        ),
        DeGaps.v8,
        DeToggleTile(
          title: NotificationConstants.FOREGROUND_TITLE,
          value: controller.isForegroundEnabled,
          onChanged: controller.setForegroundEnabled,
          isEnabled: isSubEnabled,
        ),
        DeToggleTile(
          title: NotificationConstants.PREVIEW_TITLE,
          description: NotificationConstants.PREVIEW_DESCRIPTION,
          value: settings.previewLevel >= NotificationConstants.PREVIEW_LEVEL_FULL,
          onChanged: controller.setPreviewEnabled,
          isEnabled: isSubEnabled,
        ),
      ],
    );
  }
}
