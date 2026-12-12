import 'package:flutter/material.dart';
import '../providers/exam_provider.dart';
import '../utils/app_colors.dart';

class QuestionNavigatorSheet extends StatelessWidget {
  final ExamProvider provider;
  final VoidCallback onSubmit;

  const QuestionNavigatorSheet({
    super.key,
    required this.provider,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final questions = provider.activeQuestions;
    final total = questions.length;
    int answeredCount = 0;
    int flaggedCount = provider.flaggedIds.length;

    for (var q in questions) {
      if ((provider.userAnswers[q.id]?.isNotEmpty ?? false)) {
        answeredCount++;
      }
    }
    final unansweredCount = total - answeredCount;

    return Container(
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: context.borderColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // Title & Summary
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question Navigator',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              Text(
                'Answered: $answeredCount / $total',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildLegendItem(context, AppColors.success, 'Answered ($answeredCount)'),
              _buildLegendItem(context, AppColors.warning, 'Flagged ($flaggedCount)'),
              _buildLegendItem(context, context.textMuted, 'Unanswered ($unansweredCount)'),
            ],
          ),
          const Divider(height: 24),
          // Grid
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.45,
              ),
              child: GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.0,
                ),
                itemCount: total,
                itemBuilder: (context, index) {
                  final q = questions[index];
                  final isCurrent = index == provider.currentIndex;
                  final isAnswered =
                      provider.userAnswers[q.id]?.isNotEmpty ?? false;
                  final isFlagged = provider.flaggedIds.contains(q.id);

                  Color itemBg = context.surfaceColor;
                  Color itemBorder = context.borderColor;
                  Color textColor = context.textPrimary;

                  if (isCurrent) {
                    itemBg = AppColors.primaryBlue;
                    itemBorder = AppColors.primaryBlue;
                    textColor = Colors.white;
                  } else if (isFlagged) {
                    itemBg = context.isDarkMode
                        ? AppColors.warningBgDark.withValues(alpha: 0.35)
                        : AppColors.warningBg;
                    itemBorder = AppColors.warning;
                    textColor = AppColors.warning;
                  } else if (isAnswered) {
                    itemBg = context.isDarkMode
                        ? AppColors.successBgDark.withValues(alpha: 0.35)
                        : AppColors.successBg;
                    itemBorder = AppColors.success;
                    textColor = AppColors.success;
                  }

                  return InkWell(
                    onTap: () {
                      provider.goToQuestion(index);
                      Navigator.pop(context);
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: itemBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: itemBorder, width: isCurrent ? 2 : 1),
                      ),
                      alignment: Alignment.center,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                          if (isFlagged && !isCurrent)
                            const Positioned(
                              top: 3,
                              right: 3,
                              child: Icon(
                                Icons.flag_rounded,
                                size: 12,
                                color: AppColors.warning,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Submit Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                onSubmit();
              },
              icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
              label: const Text('Submit Exam & View Results'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(BuildContext context, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: context.textSecondary,
          ),
        ),
      ],
    );
  }
}
