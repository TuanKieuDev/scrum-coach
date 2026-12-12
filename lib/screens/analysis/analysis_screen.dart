import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import '../../models/exam_result.dart';
import '../../models/topic.dart';
import '../../providers/exam_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/circular_score_widget.dart';
import '../exam/review_answers_screen.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _testFilter = 'all'; // 'all', 'passed', 'failed'

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamProvider>();
    final history = provider.examHistory;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Results Analysis'),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryBlue,
          unselectedLabelColor: context.textSecondary,
          indicatorColor: AppColors.primaryBlue,
          indicatorWeight: 3,
          tabs: const [
            Tab(
              icon: Icon(Icons.analytics_outlined, size: 20),
              text: 'Score',
            ),
            Tab(
              icon: Icon(Icons.timer_outlined, size: 20),
              text: 'Time',
            ),
            Tab(
              icon: Icon(Icons.format_list_bulleted_rounded, size: 20),
              text: 'Test History',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // TAB 1: SCORE AVERAGE & TOPIC ACCURACY
          _buildScoreAverageTab(context, provider, history),

          // TAB 2: TIME DETAIL & PACING
          _buildTimeDetailTab(context, provider, history),

          // TAB 3: TEST DETAIL & REVIEW
          _buildTestDetailTab(context, provider, history),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 1: SCORE AVERAGE
  // =========================================================================
  Widget _buildScoreAverageTab(
    BuildContext context,
    ExamProvider provider,
    List<ExamResult> history,
  ) {
    if (history.isEmpty) {
      return _buildEmptyState(
        context,
        title: 'No Score Data Yet',
        message: 'Complete at least 1 mock exam or practice set to analyze your average score and pass rate.',
      );
    }

    final avgScore = provider.averageScore;
    final passRate = provider.passRate;
    final highest = provider.highestScore;
    final lowest = provider.lowestScore;
    final topicAccuracy = provider.topicAccuracyHistory;
    final isPassing = avgScore >= 85;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Overall Readiness & Average Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.borderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: context.isDarkMode ? 0.2 : 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              CircularScoreWidget(
                scorePercentage: avgScore.round(),
                radius: 46,
                lineWidth: 8,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Average Score',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isPassing ? context.successBgColor : context.warningBgColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isPassing ? 'PASS' : 'NEEDS WORK',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: isPassing ? AppColors.success : AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Scrum.org Standard: Minimum 85% (68/80 questions)',
                      style: TextStyle(fontSize: 12, color: context.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    LinearPercentIndicator(
                      padding: EdgeInsets.zero,
                      lineHeight: 8,
                      percent: (avgScore / 100).clamp(0.0, 1.0),
                      progressColor: isPassing ? AppColors.success : AppColors.warning,
                      backgroundColor: context.chipBg,
                      barRadius: const Radius.circular(4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // 4 Key Metric Tiles
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildMetricTile(
                  context,
                  title: 'Pass Rate',
                  value: '${passRate.toStringAsFixed(0)}%',
                  subtitle: '${history.where((r) => r.isPassed).length}/${history.length} passed',
                  icon: Icons.verified_rounded,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  context,
                  title: 'Readiness Score',
                  value: '${provider.readinessScore}%',
                  subtitle: 'Exam readiness level',
                  icon: Icons.speed_rounded,
                  color: AppColors.primaryBlue,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildMetricTile(
                  context,
                  title: 'Highest Score',
                  value: '$highest%',
                  subtitle: 'Personal best',
                  icon: Icons.trending_up_rounded,
                  color: const Color(0xFF0D9488),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  context,
                  title: 'Lowest Score',
                  value: '$lowest%',
                  subtitle: 'Room to improve',
                  icon: Icons.trending_down_rounded,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Topic Accuracy Mastery Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: context.surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.pie_chart_outline_rounded, color: AppColors.primaryBlue, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Topic Mastery',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Accuracy breakdown across the 4 Scrum domains to identify weak areas:',
                style: TextStyle(fontSize: 12, color: context.textSecondary),
              ),
              const SizedBox(height: 16),
              ...ScrumTopic.defaultTopics.map((topic) {
                final accuracy = topicAccuracy[topic.id] ?? 0.0;
                final isTopicPassed = accuracy >= 85;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(topic.icon, color: topic.color, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                topic.nameVi,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: context.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${accuracy.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isTopicPassed ? AppColors.success : (accuracy >= 70 ? AppColors.warning : AppColors.error),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      LinearPercentIndicator(
                        padding: EdgeInsets.zero,
                        lineHeight: 7,
                        percent: (accuracy / 100).clamp(0.0, 1.0),
                        progressColor: topic.color,
                        backgroundColor: context.chipBg,
                        barRadius: const Radius.circular(4),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Recent Score Trend Visualizer
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: context.surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.bar_chart_rounded, color: AppColors.primaryBlue, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Recent Score Trend',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Last ${history.length.clamp(0, 8)} tests',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryBlue),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Trend Bars
              SizedBox(
                height: 120,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: history.take(8).toList().reversed.map((res) {
                    final percent = (res.scorePercentage / 100).clamp(0.05, 1.0);
                    final isPass = res.isPassed;
                    final dateStr = DateFormat('dd/MM').format(res.timestamp);

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${res.scorePercentage}%',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isPass ? AppColors.success : AppColors.error,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: 80 * percent,
                              decoration: BoxDecoration(
                                color: isPass ? AppColors.success : AppColors.error,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              dateStr,
                              style: TextStyle(fontSize: 9.5, color: context.textMuted),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 4),
                  Text('Passed (≥85%)', style: TextStyle(fontSize: 11, color: context.textSecondary)),
                  const SizedBox(width: 16),
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: AppColors.error, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 4),
                  Text('Failed (<85%)', style: TextStyle(fontSize: 11, color: context.textSecondary)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // TAB 2: TIME DETAIL & PACING
  // =========================================================================
  Widget _buildTimeDetailTab(
    BuildContext context,
    ExamProvider provider,
    List<ExamResult> history,
  ) {
    if (history.isEmpty) {
      return _buildEmptyState(
        context,
        title: 'No Time Data Yet',
        message: 'Complete a mock exam to measure your average pace per question and total study time.',
      );
    }

    final avgPace = provider.averageTimePerQuestionSeconds;
    final totalSeconds = provider.totalTimeSpentSeconds;
    final avgTestSeconds = provider.averageTimePerTestSeconds;

    // Scrum standard pace is 45 seconds per question (60 min / 80 q)
    const targetPace = 45.0;
    final isFast = avgPace > 0 && avgPace <= targetPace;
    final paceDiff = (avgPace - targetPace).abs();
    final estimated80Min = (avgPace * 80 / 60);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Pacing per Question Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: context.surfaceColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: (isFast ? AppColors.success : AppColors.warning).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.speed_rounded,
                          color: isFast ? AppColors.success : AppColors.warning,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Average Question Pace',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                          Text(
                            'PSM I Target: 45.0s / question',
                            style: TextStyle(fontSize: 12, color: context.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: (isFast ? AppColors.success : AppColors.warning).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${avgPace.toStringAsFixed(1)}s / q',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: isFast ? AppColors.success : AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Pacing Assessment Banner
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isFast ? context.successBgColor : context.warningBgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: (isFast ? AppColors.success : AppColors.warning).withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      isFast ? Icons.bolt_rounded : Icons.warning_amber_rounded,
                      color: isFast ? AppColors.success : AppColors.warning,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isFast
                            ? 'Great pace! You are ${paceDiff.toStringAsFixed(1)}s/question faster than the PSM I target. At this speed, you will finish 80 questions in ~${estimated80Min.round()} min (${(60 - estimated80Min).round()} min left to review).'
                            : 'Heads up: You are ${paceDiff.toStringAsFixed(1)}s/question slower than the PSM I target. You would need ~${estimated80Min.round()} min for 80 questions. Practice timed drills to avoid running out of time!',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: isFast ? AppColors.success : AppColors.warning,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Duration Metrics Grid
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildMetricTile(
                  context,
                  title: 'Total Study Time',
                  value: totalSeconds >= 3600
                      ? '${totalSeconds ~/ 3600}h ${(totalSeconds % 3600) ~/ 60}m'
                      : '${totalSeconds ~/ 60}m ${totalSeconds % 60}s',
                  subtitle: 'Across all completed tests',
                  icon: Icons.hourglass_bottom_rounded,
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricTile(
                  context,
                  title: 'Avg Test Duration',
                  value: '${(avgTestSeconds / 60).floor()}m ${avgTestSeconds % 60}s',
                  subtitle: 'Average completion time',
                  icon: Icons.timelapse_rounded,
                  color: const Color(0xFF0D9488),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Exam Time Breakdown Standards Table
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: context.surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.schedule_rounded, color: AppColors.primaryBlue, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Recommended Time Benchmarks',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildTimeStandardRow(context, 'Full PSM I Mock Exam', '80 Qs', '60 min (45s/q)', true),
              _buildTimeStandardRow(context, 'Short Set (20 Qs)', '20 Qs', '15 min (45s/q)', false),
              _buildTimeStandardRow(context, 'Medium Set (25 Qs)', '25 Qs', '19 min (45s/q)', false),
              _buildTimeStandardRow(context, 'Standard Set (30 Qs)', '30 Qs', '23 min (45s/q)', false),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeStandardRow(
    BuildContext context,
    String title,
    String count,
    String timeLimit,
    bool isHighlight,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isHighlight
            ? AppColors.primaryBlue.withValues(alpha: context.isDarkMode ? 0.15 : 0.08)
            : context.chipBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isHighlight ? AppColors.primaryBlue.withValues(alpha: 0.3) : context.borderColor,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                isHighlight ? Icons.star_rounded : Icons.circle_outlined,
                size: 14,
                color: isHighlight ? AppColors.primaryBlue : context.textMuted,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w500,
                  color: context.textPrimary,
                ),
              ),
            ],
          ),
          Text(
            timeLimit,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isHighlight ? AppColors.primaryBlue : context.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 3: TEST DETAIL & REVIEW
  // =========================================================================
  Widget _buildTestDetailTab(
    BuildContext context,
    ExamProvider provider,
    List<ExamResult> history,
  ) {
    if (history.isEmpty) {
      return _buildEmptyState(
        context,
        title: 'No Tests Completed Yet',
        message: 'Your completed exam history and question-by-question review will appear here.',
      );
    }

    final filteredList = history.where((r) {
      if (_testFilter == 'passed') return r.isPassed;
      if (_testFilter == 'failed') return !r.isPassed;
      return true;
    }).toList();

    return Column(
      children: [
        // Filter Chips Bar
        Container(
          color: context.surfaceColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              _buildFilterChip('all', 'All (${history.length})'),
              const SizedBox(width: 8),
              _buildFilterChip('passed', 'Passed (${history.where((r) => r.isPassed).length})'),
              const SizedBox(width: 8),
              _buildFilterChip('failed', 'Failed (${history.where((r) => !r.isPassed).length})'),
            ],
          ),
        ),
        const Divider(height: 1),

        // Tests List
        Expanded(
          child: filteredList.isEmpty
              ? Center(
                  child: Text(
                    'No tests match the selected filter.',
                    style: TextStyle(color: context.textSecondary, fontSize: 13),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredList.length,
                  itemBuilder: (ctx, index) {
                    final res = filteredList[index];
                    final isPass = res.isPassed;
                    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(res.timestamp);
                    final minutes = (res.timeSpentSeconds / 60).floor();
                    final seconds = res.timeSpentSeconds % 60;
                    final pace = res.totalQuestions > 0
                        ? (res.timeSpentSeconds / res.totalQuestions).round()
                        : 0;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isPass
                              ? AppColors.success.withValues(alpha: 0.35)
                              : context.borderColor,
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: isPass ? context.successBgColor : context.errorBgColor,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        '${res.scorePercentage}%',
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w800,
                                          color: isPass ? AppColors.success : AppColors.error,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          res.title,
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: context.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          dateStr,
                                          style: TextStyle(fontSize: 12, color: context.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isPass ? context.successBgColor : context.errorBgColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    isPass ? 'PASS (≥85%)' : 'FAIL (<85%)',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: isPass ? AppColors.success : AppColors.error,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Details Badges Row
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                _buildDetailBadge(
                                  context,
                                  Icons.check_circle_outline_rounded,
                                  '${res.correctCount}/${res.totalQuestions} correct',
                                  isPass ? AppColors.success : context.textSecondary,
                                ),
                                if (res.timeSpentSeconds > 0) ...[
                                  _buildDetailBadge(
                                    context,
                                    Icons.timer_outlined,
                                    '${minutes}m ${seconds}s',
                                    context.textSecondary,
                                  ),
                                  _buildDetailBadge(
                                    context,
                                    Icons.speed_rounded,
                                    '${pace}s/q',
                                    pace <= 45 ? AppColors.success : AppColors.warning,
                                  ),
                                ] else
                                  _buildDetailBadge(
                                    context,
                                    Icons.timer_off_outlined,
                                    'Untimed',
                                    context.textSecondary,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Review Action Button
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ReviewAnswersScreen(
                                        result: res,
                                        questions: provider.allQuestions,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.assignment_turned_in_outlined, size: 16),
                                label: const Text('Review Answers & Explanations'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  side: BorderSide(color: AppColors.primaryBlue.withValues(alpha: 0.5)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final isSelected = _testFilter == key;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _testFilter = key;
        });
      },
      selectedColor: AppColors.primaryBlue.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        color: isSelected ? AppColors.primaryBlue : context.textSecondary,
      ),
    );
  }

  Widget _buildDetailBadge(BuildContext context, IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.chipBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 11.5, color: context.textPrimary, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildMetricTile(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: context.textPrimary,
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    color: context.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.analytics_outlined, color: AppColors.primaryBlue, size: 48),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: context.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: context.textSecondary, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

