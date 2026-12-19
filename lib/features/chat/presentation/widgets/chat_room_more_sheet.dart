import 'package:debateseason_frontend_v1/core/constants/de_icons.dart';
import 'package:debateseason_frontend_v1/core/routers/get_router_name.dart';
import 'package:debateseason_frontend_v1/features/chat/chat_constants.dart';
import 'package:debateseason_frontend_v1/features/chat/presentation/view_models/chat_notification_view_model.dart';
import 'package:debateseason_frontend_v1/features/chat/presentation/widgets/chat_sheet_menu_row.dart';
import 'package:debateseason_frontend_v1/widgets/import_de.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

/// 채팅방 헤더 ··· 버튼으로 여는 더보기 바텀시트 (토론방 알림, 신고 방침)
class ChatRoomMoreSheet extends GetView<ChatNotificationViewModel> {
  final int chatRoomId;
  final VoidCallback onTapReportPolicy;

  const ChatRoomMoreSheet({
    super.key,
    required this.chatRoomId,
    required this.onTapReportPolicy,
  });

  static void show({
    required BuildContext context,
    required int chatRoomId,
    required VoidCallback onTapReportPolicy,
  }) {
    Get.find<ChatNotificationViewModel>().load(chatRoomId);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => ChatRoomMoreSheet(
        chatRoomId: chatRoomId,
        onTapReportPolicy: onTapReportPolicy,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DeBottomSheet(
      ChatConstants.moreTitle,
      widget: Column(
        children: [
          Obx(
            () => controller.isAppNotificationOn
                ? _roomNotificationRow()
                : _appNotificationOffRow(),
          ),
          ChatSheetMenuRow(
            icon: DeIcons.icInfoGrey50,
            title: ChatConstants.reportPolicy,
            trailing: SvgPicture.asset(DeIcons.icArrowRightGrey50),
            onTap: () {
              Get.back();
              onTapReportPolicy();
            },
          ),
          SizedBox(height: MediaQuery.of(context).viewPadding.bottom),
        ],
      ),
    );
  }

  Widget _roomNotificationRow() {
    final state = controller.roomEnabled;
    final value = state.maybeWhen(success: (v) => v, orElse: () => false);
    final isLoaded = state.maybeWhen(success: (_) => true, orElse: () => false);

    return ChatSheetMenuRow(
      icon: DeIcons.icBellGrey10,
      title: ChatConstants.roomNotification,
      trailing: DeToggle(
        value: value,
        isEnabled: isLoaded,
        onChanged: (enabled) => controller.setRoomEnabled(chatRoomId, enabled),
      ),
    );
  }

  Widget _appNotificationOffRow() {
    return ChatSheetMenuRow(
      icon: DeIcons.icBellGrey10,
      title: ChatConstants.appNotificationOff,
      description: ChatConstants.appNotificationOffDescription,
      trailing: SvgPicture.asset(DeIcons.icArrowRightGrey50),
      onTap: () {
        Get.back();
        Get.toNamed(GetRouterName.notificationSettings);
      },
    );
  }
}
