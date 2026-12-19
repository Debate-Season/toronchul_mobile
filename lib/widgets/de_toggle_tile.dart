import 'package:debateseason_frontend_v1/core/constants/de_colors.dart';
import 'package:debateseason_frontend_v1/core/constants/de_dimensions.dart';
import 'package:debateseason_frontend_v1/core/constants/de_fonts.dart';
import 'package:debateseason_frontend_v1/core/constants/de_gaps.dart';
import 'package:debateseason_frontend_v1/widgets/de_text.dart';
import 'package:debateseason_frontend_v1/widgets/de_toggle.dart';
import 'package:flutter/material.dart';

/// 제목(+설명)과 스위치가 있는 설정 줄.
/// [isCard]가 true면 배경이 있는 카드 모양(예: 알림 허용)으로 그린다.
class DeToggleTile extends StatelessWidget {
  final String title;
  final String? description;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool isEnabled;
  final bool isCard;

  const DeToggleTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.description,
    this.isEnabled = true,
    this.isCard = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: DeDimensions.all16,
      decoration: BoxDecoration(
        color: isCard ? DeColors.grey110 : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: DeText(
                  title,
                  style: DeFonts.body16M.copyWith(
                    color: isEnabled ? DeColors.grey10 : DeColors.grey50,
                  ),
                ),
              ),
              DeGaps.h12,
              DeToggle(
                value: value,
                onChanged: onChanged,
                isEnabled: isEnabled,
              ),
            ],
          ),
          if (description != null) ...[
            DeGaps.v8,
            DeText(
              description ?? '',
              style: DeFonts.caption12R.copyWith(
                color: isEnabled ? DeColors.grey50 : DeColors.grey70,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
