import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/topic.dart';
import '../../providers/exam_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/topic_progress_tile.dart';
import '../exam/quiz_screen.dart';

class TopicListScreen extends StatelessWidget {
  const TopicListScreen({super.key});

  void _startTopicPractice(BuildContext context, ExamProvider provider, ScrumTopic topic) {
    final questions = provider.getQuestionsByTopic(topic.id);
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No questions available for ${topic.nameVi}')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: ctx.surfaceColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(topic.icon, color: topic.color, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic.nameVi,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: ctx.textPrimary,
                        ),
                      ),
                      Text(
                        'Total: ${questions.length} questions',
                        style: TextStyle(
                          fontSize: 13,
                          color: ctx.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Mode 1: Practice
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: ctx.borderColor),
              ),
              leading: const Icon(Icons.menu_book_rounded, color: AppColors.primaryBlue),
              title: Text('Practice Mode', style: TextStyle(fontWeight: FontWeight.w600, color: ctx.textPrimary)),
              subtitle: Text('Immediate answer checking with 2020 Scrum Guide rationale', style: TextStyle(color: ctx.textSecondary)),
              trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: ctx.textMuted),
              onTap: () {
                Navigator.pop(ctx);
                provider.startExamSession(
                  questions: questions,
                  title: topic.nameVi,
                  isPractice: true,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QuizScreen()),
                );
              },
            ),
            const SizedBox(height: 10),
            // Mode 2: Timed Quiz
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: ctx.borderColor),
              ),
              leading: const Icon(Icons.timer_outlined, color: AppColors.accentTeal),
              title: Text('Timed Quiz Mode', style: TextStyle(fontWeight: FontWeight.w600, color: ctx.textPrimary)),
              subtitle: Text('Timed test with final score report upon completion', style: TextStyle(color: ctx.textSecondary)),
              trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: ctx.textMuted),
              onTap: () {
                Navigator.pop(ctx);
                provider.startExamSession(
                  questions: questions,
                  title: 'Quiz: ${topic.nameVi}',
                  isPractice: false,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QuizScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice by Topic'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: context.isDarkMode ? 0.15 : 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                const Icon(Icons.tips_and_updates_rounded, color: AppColors.primaryBlue, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Organized according to the 4 core domains of the 2020 Scrum Guide. Master each area to ensure complete exam readiness.',
                    style: TextStyle(
                      fontSize: 13,
                      color: context.textPrimary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...ScrumTopic.defaultTopics.map((topic) {
            final count = provider.getQuestionsByTopic(topic.id).length;
            return TopicProgressTile(
              topic: topic,
              totalQuestions: count,
              onTap: () => _startTopicPractice(context, provider, topic),
            );
          }),
        ],
      ),
    );
  }
}
