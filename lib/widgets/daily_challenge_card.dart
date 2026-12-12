import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/exam_provider.dart';
import '../screens/exam/quiz_screen.dart';
import '../utils/app_colors.dart';

class DailyChallengeCard extends StatelessWidget {
  const DailyChallengeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final streak = provider.studyStreak;
    final isCompleted = provider.isDailyChallengeCompleted;
    final completedWeekdays = provider.weeklyCompletedWeekdays;
    final now = DateTime.now();

    final weekdays = [
      {'day': 1, 'label': 'Mon'},
      {'day': 2, 'label': 'Tue'},
      {'day': 3, 'label': 'Wed'},
      {'day': 4, 'label': 'Thu'},
      {'day': 5, 'label': 'Fri'},
      {'day': 6, 'label': 'Sat'},
      {'day': 7, 'label': 'Sun'},
    ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
              : [const Color(0xFFFFFBEB), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCompleted
              ? const Color(0xFF10B981).withValues(alpha: 0.4)
              : Colors.amber.withValues(alpha: isDark ? 0.3 : 0.6),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: (isCompleted ? Colors.green : Colors.amber).withValues(alpha: isDark ? 0.15 : 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row (Wrap để không bao giờ bị overflow trên màn hình nhỏ / chữ lớn)
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: (isCompleted ? const Color(0xFF10B981) : Colors.orange).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isCompleted ? Icons.check_circle_rounded : Icons.bolt_rounded,
                      size: 15,
                      color: isCompleted ? const Color(0xFF10B981) : Colors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isCompleted ? 'COMPLETED' : 'DAILY CHALLENGE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: isCompleted ? const Color(0xFF10B981) : Colors.orange.shade800,
                      ),
                    ),
                  ],
                ),
              ),

              // Streak Flame Counter
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orange.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 13)),
                    const SizedBox(width: 4),
                    Text(
                      streak > 0 ? '$streak-Day Streak' : 'Start Streak!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            ),
          ),

          const SizedBox(height: 14),

          // Title & Description
          Text(
            isCompleted ? 'Today\'s Goal Complete! 🎉' : 'Today\'s 5-Question Challenge',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isCompleted
                ? 'Awesome! You kept your study streak alive. Come back tomorrow to extend it!'
                : 'Take 5 quick curated questions to sharpen your instincts and keep your daily streak.',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: context.textSecondary,
            ),
          ),

          const SizedBox(height: 16),

          // 7-Day Weekly Streak Tracker Row
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? Colors.white10 : Colors.black12,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: weekdays.map((item) {
                final dayInt = item['day'] as int;
                final label = item['label'] as String;
                final isToday = dayInt == now.weekday;
                final isDone = completedWeekdays.contains(dayInt);

                Color dotBg;
                Widget iconChild;

                if (isDone) {
                  dotBg = const Color(0xFF10B981);
                  iconChild = const Icon(Icons.check_rounded, color: Colors.white, size: 14);
                } else if (isToday) {
                  dotBg = Colors.orange;
                  iconChild = const Text('🔥', style: TextStyle(fontSize: 11));
                } else if (dayInt < now.weekday) {
                  dotBg = isDark ? Colors.white12 : Colors.grey.shade300;
                  iconChild = Icon(Icons.close_rounded, size: 11, color: isDark ? Colors.white30 : Colors.grey.shade500);
                } else {
                  dotBg = isDark ? Colors.white10 : Colors.grey.shade200;
                  iconChild = const SizedBox.shrink();
                }

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                        color: isToday
                            ? (isDark ? Colors.amber : Colors.orange.shade800)
                            : (isDark ? Colors.white60 : Colors.black54),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: dotBg,
                        shape: BoxShape.circle,
                        border: isToday && !isDone
                            ? Border.all(color: Colors.orange, width: 2)
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: iconChild,
                    ),
                  ],
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16),

          // Action Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isCompleted ? const Color(0xFF10B981) : AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              onPressed: () {
                final questions = provider.getDailyChallengeQuestions(count: 5);
                if (questions.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Questions are not loaded yet. Pull to refresh!')),
                  );
                  return;
                }

                provider.startExamSession(
                  questions: questions,
                  title: 'Daily Scrum Challenge',
                  isPractice: true,
                );

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QuizScreen()),
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isCompleted ? Icons.replay_rounded : Icons.play_arrow_rounded,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isCompleted ? 'Practice Today\'s 5 Again' : 'Start 5 Questions',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

