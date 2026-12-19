import 'package:debateseason_frontend_v1/core/constants/de_colors.dart';
import 'package:debateseason_frontend_v1/core/constants/de_dimensions.dart';
import 'package:debateseason_frontend_v1/widgets/de_gesture_detector.dart';
import 'package:flutter/material.dart';

/// 켜기/끄기 스위치. [isEnabled]가 false면 눌리지 않고 흐리게 보인다.
class DeToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool isEnabled;

  const DeToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.isEnabled = true,
  });

  static const _duration = Duration(milliseconds: 150);

  @override
  Widget build(BuildContext context) {
    return DeGestureDetector(
      onTap: isEnabled ? () => onChanged?.call(!value) : null,
      child: AnimatedContainer(
        duration: _duration,
        width: 50,
        height: 30,
        padding: DeDimensions.all2,
        decoration: BoxDecoration(
          color: _trackColor(),
          borderRadius: BorderRadius.circular(15),
        ),
        child: AnimatedAlign(
          duration: _duration,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: isEnabled ? DeColors.white : DeColors.grey50,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  Color _trackColor() {
    if (!value) return DeColors.grey90;
    return isEnabled ? DeColors.brand : DeColors.tag;
  }
}
