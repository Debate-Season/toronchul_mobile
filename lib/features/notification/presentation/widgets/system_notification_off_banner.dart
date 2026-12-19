import 'package:debateseason_frontend_v1/core/constants/de_colors.dart';
import 'package:debateseason_frontend_v1/core/constants/de_dimensions.dart';
import 'package:debateseason_frontend_v1/core/constants/de_fonts.dart';
import 'package:debateseason_frontend_v1/core/constants/de_gaps.dart';
import 'package:debateseason_frontend_v1/core/constants/de_icons.dart';
import 'package:debateseason_frontend_v1/features/notification/notification_constants.dart';
import 'package:debateseason_frontend_v1/widgets/import_de.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 기기(OS) 알림이 꺼져 있을 때 보여주는 안내. 누르면 시스템 설정으로 이동.
class SystemNotificationOffBanner extends StatelessWidget {
  final VoidCallback onTap;

  const SystemNotificationOffBanner({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return DeGestureDetector(
      onTap: onTap,
      child: Container(
        padding: DeDimensions.all16,
        decoration: BoxDecoration(
          color: DeColors.grey110,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DeText(
                    NotificationConstants.SYSTEM_OFF_TITLE,
                    style: DeFonts.body16M,
                  ),
                  DeGaps.v4,
                  DeText(
                    NotificationConstants.SYSTEM_OFF_DESCRIPTION,
                    style: DeFonts.caption12R.copyWith(color: DeColors.grey50),
                  ),
                ],
              ),
            ),
            SvgPicture.asset(DeIcons.icArrowRightGrey50),
          ],
        ),
      ),
    );
  }
}
