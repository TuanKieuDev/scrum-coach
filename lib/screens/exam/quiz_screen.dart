import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/exam_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/question_navigator_sheet.dart';
import '../../widgets/question_option_tile.dart';
import '../../widgets/ai_tutor_sheet.dart';
import '../../services/ad_service.dart';
import 'exam_result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _hasHandledTimeExpired = false;

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _showSubmitConfirmation(BuildContext context, ExamProvider provider) {
    final questions = provider.activeQuestions;
    int answeredCount = 0;
    for (var q in questions) {
      if ((provider.userAnswers[q.id]?.isNotEmpty ?? false)) {
        answeredCount++;
      }
    }
    final unansweredCount = questions.length - answeredCount;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Submit Exam?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('You have answered $answeredCount / ${questions.length} questions.'),
            if (unansweredCount > 0) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.errorBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '$unansweredCount unanswered questions will be marked incorrect.',
                        style: const TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep Going'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue),
            onPressed: () async {
              Navigator.pop(ctx);
              final result = await provider.submitExam();
              if (context.mounted) {
                AdService.instance.showInterstitialAd(
                  onDismissed: () {
                    if (context.mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ExamResultScreen(result: result),
                        ),
                      );
                    }
                  },
                );
              }
            },
            child: const Text('Submit & Grade'),
          ),
        ],
      ),
    );
  }

  void _handleTimeExpired(BuildContext context, ExamProvider provider) {
    if (_hasHandledTimeExpired) return;
    _hasHandledTimeExpired = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.timer_off_rounded, color: AppColors.error, size: 52),
        title: const Text('TIME IS UP!', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text(
          'Your exam time has expired.\nYour answers have been automatically submitted and graded.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, height: 1.4),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue),
              onPressed: () {
                Navigator.pop(ctx);
                final result = provider.lastExamResult;
                if (result != null && context.mounted) {
                  AdService.instance.showInterstitialAd(
                    onDismissed: () {
                      if (context.mounted) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExamResultScreen(result: result),
                          ),
                        );
                      }
                    },
                  );
                }
              },
              child: const Text('View Score & Results'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExamProvider>(
      builder: (context, provider, _) {
        // Auto-navigate when time expires in timed exam mode
        if (!provider.isPracticeMode && provider.isTimeExpired && provider.lastExamResult != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _handleTimeExpired(context, provider);
            }
          });
        }

        final currentQ = provider.currentQuestion;

        if (currentQ == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Exam Finished')),
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Return to Home'),
              ),
            ),
          );
        }

        final questions = provider.activeQuestions;
        final totalQuestions = questions.length;
        final currentIndex = provider.currentIndex;
        final isChecked = provider.isQuestionChecked(currentQ.id);
        final userSelections = provider.userAnswers[currentQ.id] ?? [];
        final isFlagged = provider.flaggedIds.contains(currentQ.id);
        final isBookmarked = provider.bookmarkedIds.contains(currentQ.id);

        final isUrgentTime = provider.remainingSeconds > 0 && provider.remainingSeconds <= 60;
        final isWarningTime = provider.remainingSeconds > 60 && provider.remainingSeconds <= 300;

        return Scaffold(
          appBar: AppBar(
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Exit Exam?'),
                    content: const Text(
                      'The timer is still running. If you exit now, your current progress will not be saved.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Continue Exam'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                        onPressed: () {
                          provider.clearTimeExpired();
                          Navigator.pop(ctx);
                          Navigator.pop(context);
                        },
                        child: const Text('Exit'),
                      ),
                    ],
                  ),
                );
              },
            ),
            title: Text(
              provider.activeTitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            actions: [
              // Bookmark Button
              IconButton(
                icon: Icon(
                  isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: isBookmarked ? AppColors.primaryBlue : context.textSecondary,
                ),
                tooltip: 'Bookmark this question',
                onPressed: () => provider.toggleBookmarkCurrent(),
              ),
              // Flag for Review Button
              IconButton(
                icon: Icon(
                  isFlagged ? Icons.flag_rounded : Icons.flag_outlined,
                  color: isFlagged ? AppColors.warning : context.textSecondary,
                ),
                tooltip: 'Flag for review',
                onPressed: () => provider.toggleFlagCurrent(),
              ),
              // Grid Navigator Button
              IconButton(
                icon: Icon(Icons.grid_view_rounded, color: context.textPrimary),
                tooltip: 'Question navigator',
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => QuestionNavigatorSheet(
                      provider: provider,
                      onSubmit: () => _showSubmitConfirmation(context, provider),
                    ),
                  );
                },
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                color: context.surfaceColor,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Question ${currentIndex + 1} / $totalQuestions',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        // Real Exam Countdown Timer
                        if (!provider.isPracticeMode)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isUrgentTime
                                  ? context.errorBgColor
                                  : (isWarningTime ? context.warningBgColor : context.chipBg),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isUrgentTime
                                    ? AppColors.error
                                    : (isWarningTime ? AppColors.warning : context.borderColor),
                                width: isUrgentTime ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.timer_outlined,
                                  size: 16,
                                  color: isUrgentTime
                                      ? AppColors.error
                                      : (isWarningTime ? AppColors.warning : AppColors.primaryBlue),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _formatTime(provider.remainingSeconds),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: isUrgentTime
                                        ? AppColors.error
                                        : (isWarningTime ? AppColors.warning : AppColors.primaryBlue),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: context.successBgColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Practice Mode (Untimed)',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.success,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (currentIndex + 1) / totalQuestions,
                        backgroundColor: context.borderColor,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
                        minHeight: 5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Topic & Type Badges
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        currentQ.topic,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: currentQ.isMultiSelect
                            ? AppColors.accentPurple.withValues(alpha: 0.12)
                            : context.chipBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        currentQ.isMultiSelect
                            ? 'Select ${currentQ.correctAnswers.length} correct answers'
                            : 'Select 1 correct answer',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: currentQ.isMultiSelect
                              ? AppColors.accentPurple
                              : context.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Question Text
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: context.surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: context.borderColor),
                  ),
                  child: Text(
                    currentQ.question,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Options Header
                Text(
                  'Options:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: context.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                ...List.generate(currentQ.options.length, (optIndex) {
                  final isSelected = userSelections.contains(optIndex);
                  OptionState state = OptionState.unselected;

                  if (provider.isPracticeMode && isChecked) {
                    final isCorrect = currentQ.correctAnswers.contains(optIndex);
                    if (isCorrect) {
                      state = OptionState.correct;
                    } else if (isSelected) {
                      state = OptionState.incorrect;
                    }
                  } else if (isSelected) {
                    state = OptionState.selected;
                  }

                  return QuestionOptionTile(
                    index: optIndex,
                    text: currentQ.options[optIndex],
                    isMultiSelect: currentQ.isMultiSelect,
                    state: state,
                    onTap: () {
                      if (!isChecked || !provider.isPracticeMode) {
                        provider.toggleOption(optIndex);
                      }
                    },
                  );
                }),
                // Practice Mode: Check Answer Button & Explanation
                if (provider.isPracticeMode) ...[
                  const SizedBox(height: 10),
                  if (!isChecked)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: userSelections.isEmpty
                            ? null
                            : () => provider.checkCurrentAnswer(),
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Check Answer'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentTeal,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    )
                  else ...[
                    // Detailed Explanation Box
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: currentQ.isAnswerCorrect(userSelections)
                            ? context.successBgColor
                            : context.errorBgColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: currentQ.isAnswerCorrect(userSelections)
                              ? AppColors.success.withValues(alpha: 0.3)
                              : AppColors.error.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                currentQ.isAnswerCorrect(userSelections)
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded,
                                color: currentQ.isAnswerCorrect(userSelections)
                                    ? AppColors.success
                                    : AppColors.error,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                currentQ.isAnswerCorrect(userSelections)
                                    ? 'Correct!'
                                    : 'Incorrect!',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: currentQ.isAnswerCorrect(userSelections)
                                      ? AppColors.success
                                      : AppColors.error,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          Text(
                            'Explanation (2020 Scrum Guide):',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            currentQ.explanation,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: context.textPrimary,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF6366F1),
                                side: const BorderSide(color: Color(0xFF6366F1)),
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: const Icon(Icons.tips_and_updates_rounded, size: 16),
                              label: const Text(
                                'Exam Trap Analysis & Scrum Guide',
                                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                              ),
                              onPressed: () => AiTutorSheet.show(context, currentQ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 80),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: context.surfaceColor,
              border: Border(top: BorderSide(color: context.borderColor, width: 1)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    // Previous button
                    if (currentIndex > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => provider.previousQuestion(),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                            textStyle: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.arrow_back_rounded, size: 18),
                              SizedBox(width: 6),
                              Text('Previous'),
                            ],
                          ),
                        ),
                      ),
                    if (currentIndex > 0) const SizedBox(width: 12),
                    // Next or Submit button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (currentIndex < totalQuestions - 1) {
                            provider.nextQuestion();
                          } else {
                            _showSubmitConfirmation(context, provider);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: currentIndex == totalQuestions - 1
                              ? AppColors.success
                              : AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 48),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: currentIndex == totalQuestions - 1
                            ? const Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check_circle_outline_rounded, size: 18),
                                  SizedBox(width: 6),
                                  Text('Finish / Submit'),
                                ],
                              )
                            : const Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('Next'),
                                  SizedBox(width: 6),
                                  Icon(Icons.arrow_forward_rounded, size: 18),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
