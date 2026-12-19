import 'package:debateseason_frontend_v1/core/constants/de_colors.dart';
import 'package:debateseason_frontend_v1/core/constants/de_dimensions.dart';
import 'package:debateseason_frontend_v1/core/constants/de_fonts.dart';
import 'package:debateseason_frontend_v1/core/constants/de_gaps.dart';
import 'package:debateseason_frontend_v1/widgets/import_de.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// 채팅방 더보기 바텀시트의 메뉴 한 줄 (아이콘 + 제목(+설명) + 오른쪽 위젯)
class ChatSheetMenuRow extends StatelessWidget {
  final String icon;
  final String title;
  final String? description;
  final Widget trailing;
  final VoidCallback? onTap;

  const ChatSheetMenuRow({
    super.key,
    required this.icon,
    required this.title,
    required this.trailing,
    this.description,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return DeGestureDetector(
      onTap: onTap,
      child: Padding(
        padding: DeDimensions.vertical12,
        child: Row(
          children: [
            SvgPicture.asset(
              icon,
              width: 24,
              height: 24,
              colorFilter:
                  const ColorFilter.mode(DeColors.grey10, BlendMode.srcIn),
            ),
            DeGaps.h12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DeText(title, style: DeFonts.body16M),
                  if (description != null)
                    DeText(
                      description ?? '',
                      style: DeFonts.caption12R.copyWith(
                        color: DeColors.grey50,
                      ),
                    ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
