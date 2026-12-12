import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/exam_result.dart';
import '../../models/question.dart';
import '../../providers/exam_provider.dart';
import '../../utils/app_colors.dart';
import '../../widgets/ai_tutor_sheet.dart';

class ReviewAnswersScreen extends StatefulWidget {
  final ExamResult result;
  final List<Question> questions;

  const ReviewAnswersScreen({
    super.key,
    required this.result,
    required this.questions,
  });

  @override
  State<ReviewAnswersScreen> createState() => _ReviewAnswersScreenState();
}

class _ReviewAnswersScreenState extends State<ReviewAnswersScreen> {
  String _filter = 'all'; // 'all', 'wrong', 'correct', 'flagged'

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamProvider>();

    final sessionQuestions = widget.result.userAnswers.isNotEmpty
        ? widget.questions.where((q) {
            return widget.result.userAnswers.keys.any((ansId) =>
                ansId == q.id || ansId.startsWith('${q.id}_c'));
          }).toList()
        : widget.questions;
    final listToFilter = sessionQuestions.isNotEmpty ? sessionQuestions : widget.questions;

    final filteredList = listToFilter.where((q) {
      // Find matching answer key in userAnswers (clean or simulated id)
      final matchingKey = widget.result.userAnswers.keys.firstWhere(
        (k) => k == q.id || k.startsWith('${q.id}_c'),
        orElse: () => q.id,
      );
      final userSelected = widget.result.userAnswers[matchingKey] ?? [];
      final isCorrect = q.isAnswerCorrect(userSelected);
      final isFlagged = provider.flaggedIds.contains(q.id);

      if (_filter == 'wrong') return !isCorrect;
      if (_filter == 'correct') return isCorrect;
      if (_filter == 'flagged') return isFlagged;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Answers & Explanations'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter Tabs
          Container(
            color: context.surfaceColor,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('all', 'All (${widget.questions.length})'),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'wrong',
                    'Incorrect (${widget.result.totalQuestions - widget.result.correctCount})',
                    AppColors.error,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'correct',
                    'Correct (${widget.result.correctCount})',
                    AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'flagged',
                    'Flagged (${provider.flaggedIds.length})',
                    AppColors.warning,
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: context.borderColor),
          // List of questions
          Expanded(
            child: filteredList.isEmpty
                ? Center(
                    child: Text(
                      'No questions found in this category.',
                      style: TextStyle(color: context.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final q = filteredList[index];
                      final userSelected = widget.result.userAnswers[q.id] ?? [];
                      final isCorrect = q.isAnswerCorrect(userSelected);
                      final isBookmarked = provider.bookmarkedIds.contains(q.id);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.surfaceColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isCorrect
                                ? AppColors.success.withValues(alpha: 0.35)
                                : AppColors.error.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header: Number + Result Badge + Bookmark
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isCorrect ? context.successBgColor : context.errorBgColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isCorrect
                                            ? Icons.check_circle_rounded
                                            : Icons.cancel_rounded,
                                        size: 16,
                                        color: isCorrect ? AppColors.success : AppColors.error,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        isCorrect ? 'CORRECT' : 'INCORRECT',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: isCorrect ? AppColors.success : AppColors.error,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: context.chipBg,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    q.topic,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: context.textSecondary,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: Icon(
                                    isBookmarked
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    color: isBookmarked
                                        ? AppColors.primaryBlue
                                        : context.textMuted,
                                    size: 22,
                                  ),
                                  onPressed: () => provider.toggleBookmark(q.id),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Question Text
                            Text(
                              q.question,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 14),
                            // Options List with status
                            ...List.generate(q.options.length, (optIdx) {
                              final isUserChoice = userSelected.contains(optIdx);
                              final isCorrectChoice = q.correctAnswers.contains(optIdx);

                              Color optBg = context.surfaceColor;
                              Color optBorder = context.borderColor;
                              Color optTextColor = context.textPrimary;
                              IconData? statusIcon;
                              Color? iconColor;

                              if (isCorrectChoice) {
                                optBg = context.isDarkMode
                                    ? AppColors.successBgDark.withValues(alpha: 0.35)
                                    : AppColors.successBg;
                                optBorder = AppColors.success;
                                optTextColor = context.isDarkMode
                                    ? const Color(0xFF6EE7B7)
                                    : const Color(0xFF065F46);
                                statusIcon = Icons.check_circle_rounded;
                                iconColor = AppColors.success;
                              } else if (isUserChoice && !isCorrectChoice) {
                                optBg = context.isDarkMode
                                    ? AppColors.errorBgDark.withValues(alpha: 0.35)
                                    : AppColors.errorBg;
                                optBorder = AppColors.error;
                                optTextColor = context.isDarkMode
                                    ? const Color(0xFFFCA5A5)
                                    : const Color(0xFF991B1B);
                                statusIcon = Icons.cancel_rounded;
                                iconColor = AppColors.error;
                              }

                              final letter = String.fromCharCode(65 + optIdx);

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: optBg,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: optBorder,
                                    width: isUserChoice || isCorrectChoice ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: isCorrectChoice
                                            ? AppColors.success
                                            : (isUserChoice ? AppColors.error : context.chipBg),
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        letter,
                                        style: TextStyle(
                                          color: isCorrectChoice || isUserChoice
                                              ? Colors.white
                                              : context.textSecondary,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        q.options[optIdx],
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: isUserChoice || isCorrectChoice
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                          color: optTextColor,
                                        ),
                                      ),
                                    ),
                                    if (statusIcon != null) ...[
                                      const SizedBox(width: 8),
                                      Icon(statusIcon, color: iconColor, size: 20),
                                    ],
                                  ],
                                ),
                              );
                            }),
                            const SizedBox(height: 10),
                            // Explanation
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: context.chipBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: context.borderColor),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.menu_book_rounded, size: 16, color: AppColors.primaryBlue),
                                      SizedBox(width: 6),
                                      Text(
                                        'Explanation (2020 Scrum Guide):',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    q.explanation,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: context.textPrimary,
                                      height: 1.4,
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
                                      onPressed: () => AiTutorSheet.show(context, q),
                                    ),
                                  ),
                                ],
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

  Widget _buildFilterChip(String key, String label, [Color? color]) {
    final isSelected = _filter == key;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _filter = key),
      selectedColor: (color ?? AppColors.primaryBlue).withValues(alpha: 0.15),
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        color: isSelected ? (color ?? AppColors.primaryBlue) : context.textSecondary,
      ),
      side: BorderSide(
        color: isSelected ? (color ?? AppColors.primaryBlue) : context.borderColor,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
