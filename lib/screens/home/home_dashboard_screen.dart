import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/exam_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/circular_score_widget.dart';
import '../../widgets/daily_challenge_card.dart';
import '../../widgets/stat_badge.dart';
import '../analysis/analysis_screen.dart';
import '../bookmarks/bookmarks_screen.dart';
import '../exam/quiz_screen.dart';
import '../flashcards/flashcards_screen.dart';
import '../mistakes/mistake_bank_screen.dart';
import '../practice_exam/practice_exam_screen.dart';
import '../scrum_guide/scrum_guide_screen.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ExamProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading PSM I question bank...'),
                ],
              ),
            ),
          );
        }

        final readiness = provider.readinessScore;
        final totalQuestions = provider.allQuestions.length;
        final mistakesCount = provider.mistakeIds.length;
        final bookmarksCount = provider.bookmarkedIds.length;

        return Scaffold(
          appBar: AppBar(
            elevation: 0,
            title: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/icon/app_icon.png',
                    width: 36,
                    height: 36,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Scrum Coach',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimary,
                        ),
                      ),
                      Text(
                        'PSM I Exam Prep',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: context.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: context.isDarkMode ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.orange.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 13)),
                    const SizedBox(width: 4),
                    Text(
                      '${provider.studyStreak}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: context.isDarkMode ? Colors.amber : Colors.orange.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  context.isDarkMode ? Icons.wb_sunny_rounded : Icons.dark_mode_rounded,
                  color: context.isDarkMode ? Colors.amber : AppColors.primaryBlue,
                ),
                tooltip: context.isDarkMode ? 'Switch to Light mode' : 'Switch to Dark mode',
                onPressed: () {
                  context.read<ThemeProvider>().toggleTheme(context);
                },
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => provider.refreshQuestions(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Readiness Score Card
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AnalysisScreen()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: context.surfaceColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: context.borderColor),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: context.isDarkMode ? 0.2 : 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            CircularScoreWidget(
                              scorePercentage: readiness,
                              radius: 46,
                              lineWidth: 8,
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Exam Readiness Score',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: context.textPrimary,
                                        ),
                                      ),
                                      Icon(Icons.arrow_forward_ios_rounded, size: 12, color: context.textMuted),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    readiness >= 85
                                        ? 'Great job! You meet the 85% passing benchmark.'
                                        : 'Passing threshold: 85% or higher on official exam.',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: context.textSecondary,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: readiness >= 85
                                              ? context.successBgColor
                                              : context.warningBgColor,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          readiness >= 85
                                              ? 'Status: Exam Ready'
                                              : 'Status: Needs Practice',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: readiness >= 85
                                                ? AppColors.success
                                                : AppColors.warning,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'View analysis >',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primaryBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Quick Stats Row
                  Row(
                    children: [
                      Expanded(
                        child: StatBadge(
                          icon: Icons.check_circle_outline_rounded,
                          label: 'Answered',
                          value: '${provider.totalQuestionsAnswered}',
                          iconColor: AppColors.primaryBlue,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatBadge(
                          icon: Icons.pie_chart_outline_rounded,
                          label: 'Accuracy',
                          value: '${provider.overallAccuracy.toStringAsFixed(0)}%',
                          iconColor: AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: StatBadge(
                          icon: Icons.local_fire_department_rounded,
                          label: 'Streak',
                          value: '${provider.studyStreak} days',
                          iconColor: AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Daily Challenge Card
                  const DailyChallengeCard(),
                  const SizedBox(height: 18),

                  // Hero Exam Banner (Mock Test)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryBlue.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.timer_outlined, color: Colors.white, size: 14),
                                    SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        '80 Questions • 60 Minutes • 85% Passing Mark',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'PSM I Mock Exam Simulator',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          provider.hasFullBank
                              ? '80 random questions picked from your bank of $totalQuestions questions adhering to the 2020 Scrum Guide.'
                              : 'Realistic 80-question / 60-minute simulation mode based on $totalQuestions questions in your question bank.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              final questions = provider.getFullMockExamQuestions(targetCount: 80);
                              provider.startExamSession(
                                questions: questions,
                                title: 'PSM I Full Mock Exam',
                                isPractice: false,
                                timeLimitSeconds: 60 * 60,
                              );
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const QuizScreen()),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              elevation: 0,
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.play_arrow_rounded, size: 22),
                                SizedBox(width: 6),
                                Text(
                                  'Start Full Mock Exam',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Section Title: Study Modes
                  Text(
                    'Study Modes',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Grid of Features
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth >= 600 ? 3 : 2;
                      final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.35);
                      return GridView(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 128 * textScale,
                        ),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                      // 1. Topic Practice
                      _buildFeatureCard(
                        context: context,
                        icon: Icons.category_rounded,
                        iconColor: AppColors.primaryBlue,
                        title: 'Practice by Topic',
                        subtitle: '4 Scrum Domains',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PracticeExamScreen(initialTabIndex: 1),
                            ),
                          );
                        },
                      ),
                      // 2. Quick Practice
                      _buildFeatureCard(
                        context: context,
                        icon: Icons.bolt_rounded,
                        iconColor: AppColors.accentTeal,
                        title: 'Quick 10 Quiz',
                        subtitle: '10 instant feedback questions',
                        onTap: () {
                          final quick10 = (List.of(provider.allQuestions)..shuffle()).take(10).toList();
                          provider.startExamSession(
                            questions: quick10,
                            title: 'Quick 10 Practice',
                            isPractice: true,
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const QuizScreen()),
                          );
                        },
                      ),
                      // 3. Mistakes Bank
                      _buildFeatureCard(
                        context: context,
                        icon: Icons.error_rounded,
                        iconColor: AppColors.error,
                        title: 'Mistake Bank',
                        subtitle: '$mistakesCount questions to review',
                        badge: mistakesCount > 0 ? '$mistakesCount' : null,
                        badgeColor: AppColors.error,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const MistakeBankScreen()),
                          );
                        },
                      ),
                      // 4. Bookmarks
                      _buildFeatureCard(
                        context: context,
                        icon: Icons.bookmark_rounded,
                        iconColor: AppColors.warning,
                        title: 'Saved Questions',
                        subtitle: '$bookmarksCount bookmarked',
                        badge: bookmarksCount > 0 ? '$bookmarksCount' : null,
                        badgeColor: AppColors.warning,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const BookmarksScreen()),
                          );
                        },
                      ),
                      // 5. Flashcards
                      _buildFeatureCard(
                        context: context,
                        icon: Icons.style_rounded,
                        iconColor: AppColors.accentPurple,
                        title: 'Scrum Flashcards',
                        subtitle: '13 core definitions',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const FlashcardsScreen()),
                          );
                        },
                      ),
                      // 6. Scrum Guide 2020
                      _buildFeatureCard(
                        context: context,
                        icon: Icons.menu_book_rounded,
                        iconColor: const Color(0xFF059669),
                        title: 'Scrum Guide 2020',
                        subtitle: 'Scrum Guide & Exam Traps',
                        badge: 'Guide',
                        badgeColor: const Color(0xFF059669),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ScrumGuideScreen()),
                          );
                        },
                      ),
                    ],
                  );
                    },
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeatureCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    String? badge,
    Color? badgeColor,
  }) {
    final isDark = context.isDarkMode;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            iconColor.withValues(alpha: isDark ? 0.18 : 0.10),
            iconColor.withValues(alpha: isDark ? 0.06 : 0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: iconColor.withValues(alpha: isDark ? 0.30 : 0.22),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: [
              // Large subtle watermark icon filling the empty right/bottom space
              Positioned(
                right: -12,
                bottom: -14,
                child: Icon(
                  icon,
                  size: 84,
                  color: iconColor.withValues(alpha: isDark ? 0.12 : 0.09),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: iconColor,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: iconColor.withValues(alpha: 0.30),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Icon(icon, color: Colors.white, size: 27),
                        ),
                        if (badge != null)
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: badgeColor ?? iconColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                badge,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: context.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: context.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
