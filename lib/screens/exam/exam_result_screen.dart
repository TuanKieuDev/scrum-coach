import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/exam_result.dart';
import '../../providers/exam_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/circular_score_widget.dart';
import '../../widgets/ad_banner_widget.dart';
import 'quiz_screen.dart';
import 'review_answers_screen.dart';

class ExamResultScreen extends StatelessWidget {
  final ExamResult result;

  const ExamResultScreen({super.key, required this.result});

  String _formatTime(int totalSeconds) {
    if (totalSeconds <= 0) return 'Untimed';
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes}m ${seconds}s';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ExamProvider>();
    final isPassed = result.isPassed;
    final bannerBg = isPassed
        ? const LinearGradient(colors: [Color(0xFF059669), Color(0xFF10B981)])
        : const LinearGradient(colors: [Color(0xFFDC2626), Color(0xFFEF4444)]);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exam Results'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Pass/Fail Hero Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: bannerBg,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: (isPassed ? AppColors.success : AppColors.error).withValues(alpha: 0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(
                    isPassed ? Icons.workspace_premium_rounded : Icons.info_outline_rounded,
                    color: Colors.white,
                    size: 56,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isPassed ? 'CONGRATULATIONS! YOU PASSED' : 'NEEDS IMPROVEMENT (85% PASSING SCORE)',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isPassed
                        ? 'You met the official Scrum.org PSM I benchmark requirement of 85%!'
                        : 'The PSM I exam requires at least 85% to pass. Review your missed questions below and try again!',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Score Summary Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: context.borderColor),
              ),
              child: Column(
                children: [
                  CircularScoreWidget(
                    scorePercentage: result.scorePercentage,
                    radius: 70,
                    lineWidth: 12,
                    subtitle: isPassed ? 'PASSED' : 'FAILED',
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 10),
                  // Stats row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMetricItem(
                        context: context,
                        icon: Icons.check_circle_outline_rounded,
                        color: AppColors.success,
                        title: 'Correct',
                        value: '${result.correctCount}',
                      ),
                      _buildMetricItem(
                        context: context,
                        icon: Icons.highlight_off_rounded,
                        color: AppColors.error,
                        title: 'Incorrect',
                        value: '${result.totalQuestions - result.correctCount}',
                      ),
                      _buildMetricItem(
                        context: context,
                        icon: Icons.format_list_numbered_rounded,
                        color: AppColors.primaryBlue,
                        title: 'Total',
                        value: '${result.totalQuestions}',
                      ),
                      _buildMetricItem(
                        context: context,
                        icon: Icons.timer_outlined,
                        color: AppColors.accentTeal,
                        title: 'Time',
                        value: _formatTime(result.timeSpentSeconds),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Topic Performance Breakdown
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: context.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Performance by Scrum Domain:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (result.topicTotal.isEmpty)
                    Text('No domain breakdown available.', style: TextStyle(color: context.textSecondary))
                  else
                    ...result.topicTotal.entries.map((entry) {
                      final topicName = entry.key;
                      final total = entry.value;
                      final correct = result.topicCorrect[topicName] ?? 0;
                      final percent = total > 0 ? (correct / total) : 0.0;
                      final percentInt = (percent * 100).round();

                      Color barColor = AppColors.error;
                      if (percentInt >= 85) {
                        barColor = AppColors.success;
                      } else if (percentInt >= 70) {
                        barColor = AppColors.warning;
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  topicName,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: context.textPrimary,
                                  ),
                                ),
                                Text(
                                  '$correct / $total ($percentInt%)',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: barColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: percent,
                                backgroundColor: context.chipBg,
                                valueColor: AlwaysStoppedAnimation<Color>(barColor),
                                minHeight: 7,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Actions
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReviewAnswersScreen(
                        result: result,
                        questions: provider.activeQuestions,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text('Review All Answers & Explanations'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Practice wrong questions only if there are mistakes
            if (result.totalQuestions - result.correctCount > 0) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    final wrongQuestions = provider.activeQuestions.where((q) {
                      final userSelected = result.userAnswers[q.id] ?? [];
                      return !q.isAnswerCorrect(userSelected);
                    }).toList();

                    provider.startExamSession(
                      questions: wrongQuestions,
                      title: 'Review Mistakes',
                      isPractice: true,
                    );

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const QuizScreen()),
                    );
                  },
                  icon: const Icon(Icons.replay_rounded, color: AppColors.error),
                  label: Text('Practice ${result.totalQuestions - result.correctCount} Missed Questions'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Return to Home',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AdBannerWidget(),
    );
  }

  Widget _buildMetricItem({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String title,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: context.textSecondary,
          ),
        ),
      ],
    );
  }
}
