import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

enum OptionState {
  unselected,
  selected,
  correct,
  incorrect,
}

class QuestionOptionTile extends StatelessWidget {
  final int index;
  final String text;
  final bool isMultiSelect;
  final OptionState state;
  final VoidCallback onTap;

  const QuestionOptionTile({
    super.key,
    required this.index,
    required this.text,
    required this.isMultiSelect,
    required this.state,
    required this.onTap,
  });

  String get optionLetter {
    return String.fromCharCode(65 + index); // A, B, C, D...
  }

  @override
  Widget build(BuildContext context) {
    Color borderColor;
    Color bgColor;
    Color badgeColor;
    Color badgeTextColor;
    IconData? stateIcon;

    switch (state) {
      case OptionState.selected:
        borderColor = AppColors.primaryBlue;
        bgColor = AppColors.primaryBlue.withValues(alpha: context.isDarkMode ? 0.22 : 0.08);
        badgeColor = AppColors.primaryBlue;
        badgeTextColor = Colors.white;
        break;
      case OptionState.correct:
        borderColor = AppColors.success;
        bgColor = context.isDarkMode
            ? AppColors.successBgDark.withValues(alpha: 0.35)
            : AppColors.successBg;
        badgeColor = AppColors.success;
        badgeTextColor = Colors.white;
        stateIcon = Icons.check_circle_rounded;
        break;
      case OptionState.incorrect:
        borderColor = AppColors.error;
        bgColor = context.isDarkMode
            ? AppColors.errorBgDark.withValues(alpha: 0.35)
            : AppColors.errorBg;
        badgeColor = AppColors.error;
        badgeTextColor = Colors.white;
        stateIcon = Icons.cancel_rounded;
        break;
      case OptionState.unselected:
        borderColor = context.borderColor;
        bgColor = context.surfaceColor;
        badgeColor = context.chipBg;
        badgeTextColor = context.textSecondary;
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(
                color: borderColor,
                width: state == OptionState.unselected ? 1.2 : 2,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Option letter badge (A, B, C...)
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    shape: isMultiSelect ? BoxShape.rectangle : BoxShape.circle,
                    borderRadius: isMultiSelect ? BorderRadius.circular(8) : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    optionLetter,
                    style: TextStyle(
                      color: badgeTextColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // Text content
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: state == OptionState.incorrect
                          ? AppColors.error
                          : context.textPrimary,
                      fontSize: 14.5,
                      fontWeight: state == OptionState.selected || state == OptionState.correct
                          ? FontWeight.w600
                          : FontWeight.w400,
                      height: 1.35,
                    ),
                  ),
                ),
                if (stateIcon != null) ...[
                  const SizedBox(width: 10),
                  Icon(stateIcon, color: badgeColor, size: 22),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
