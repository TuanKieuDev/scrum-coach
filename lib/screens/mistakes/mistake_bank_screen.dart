import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/exam_provider.dart';
import '../../utils/app_colors.dart';
import '../exam/quiz_screen.dart';

class MistakeBankScreen extends StatelessWidget {
  const MistakeBankScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamProvider>();
    final mistakeQuestions = provider.getMistakeQuestions();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mistake Bank'),
      ),
      body: mistakeQuestions.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: context.successBgColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_outline_rounded,
                        color: AppColors.success,
                        size: 56,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No mistakes recorded!',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Any questions you answer incorrectly during mock exams will automatically appear here for focused review.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: context.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                // Top Info Bar & Action
                Container(
                  padding: const EdgeInsets.all(16),
                  color: context.surfaceColor,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: context.errorBgColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.error_outline_rounded, color: AppColors.error),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${mistakeQuestions.length} questions to review',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                              ),
                            ),
                            Text(
                              'Answering correctly will automatically remove them.',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          provider.startExamSession(
                            questions: mistakeQuestions,
                            title: 'Practice Mistakes',
                            isPractice: true,
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const QuizScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        ),
                        child: const Text('Practice Now'),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: context.borderColor),
                // Questions List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: mistakeQuestions.length,
                    itemBuilder: (context, index) {
                      final q = mistakeQuestions[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.surfaceColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: context.borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlue.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    q.topic,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: Icon(Icons.delete_outline_rounded, size: 20, color: context.textMuted),
                                  tooltip: 'Remove from mistakes',
                                  onPressed: () => provider.removeMistake(q.id),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              q.question,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: context.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Correct Answer: ${q.correctAnswers.map((i) => String.fromCharCode(65 + i)).join(', ')}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
