import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/exam_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/ad_service.dart';
import '../../services/notification_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/circular_score_widget.dart';
import '../analysis/analysis_screen.dart';
import '../bookmarks/bookmarks_screen.dart';
import '../flashcards/flashcards_screen.dart';
import '../mistakes/mistake_bank_screen.dart';
import 'legal_info_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final targetDate = provider.examTargetDate;
    final daysLeft = provider.daysUntilExam;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile Header Card (Editable Name + Target Exam Countdown)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: context.surfaceColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.borderColor),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/icon/app_icon.png',
                        width: 58,
                        height: 58,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            provider.userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Goal: Professional Scrum Master I (PSM I)',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit display name',
                      icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primaryBlue),
                      onPressed: () => _showEditNameDialog(context, provider),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _pickTargetExamDate(context, provider),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: context.isDarkMode ? 0.15 : 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primaryBlue.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.event_available_rounded, size: 20, color: AppColors.primaryBlue),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            targetDate == null
                                ? 'Set your target PSM I exam date'
                                : 'Exam Date: ${DateFormat('MMM d, yyyy').format(targetDate)}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: context.textPrimary,
                            ),
                          ),
                        ),
                        if (daysLeft != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: daysLeft >= 0 ? AppColors.primaryBlue : AppColors.warning,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              daysLeft == 0
                                  ? 'Exam Day!'
                                  : daysLeft > 0
                                      ? '$daysLeft days left'
                                      : 'Completed',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => provider.updateExamTargetDate(null),
                            child: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: context.textMuted,
                            ),
                          ),
                        ] else
                          const Text(
                            'Set Date >',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Exam Readiness Card
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AnalysisScreen()),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: context.surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: context.borderColor),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircularScoreWidget(
                      scorePercentage: provider.readinessScore,
                      radius: 40,
                      lineWidth: 7,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Exam Readiness Score',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Exams Taken: ${provider.examHistory.length} • Accuracy: ${provider.overallAccuracy.toStringAsFixed(0)}%',
                            style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.textMuted),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Theme & Appearance Settings Card
          Text(
            'Appearance & Display',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textPrimary),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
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
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.accentPurple.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.palette_outlined, color: AppColors.accentPurple, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Theme Mode',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _getThemeLabel(themeProvider.themeMode),
                            style: TextStyle(
                              fontSize: 12,
                              color: context.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.light,
                        icon: Icon(Icons.wb_sunny_rounded, size: 18),
                        label: Text('Light'),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_rounded, size: 18),
                        label: Text('Dark'),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_rounded, size: 18),
                        label: Text('System'),
                      ),
                    ],
                    selected: {themeProvider.themeMode},
                    onSelectionChanged: (newSelection) {
                      themeProvider.setThemeMode(newSelection.first);
                    },
                    style: const ButtonStyle(
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Daily Study Reminder Section
          Text(
            'Notifications & Reminders',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textPrimary),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: context.surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.borderColor),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  value: provider.isReminderEnabled,
                  activeThumbColor: AppColors.primaryBlue,
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.notifications_active_rounded, color: Colors.orange, size: 22),
                  ),
                  title: Text(
                    'Daily Study Reminder',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    provider.isReminderEnabled
                        ? 'Daily at ${provider.reminderHour.toString().padLeft(2, '0')}:${provider.reminderMinute.toString().padLeft(2, '0')} to keep your streak'
                        : 'Enable to get daily 5-question reminders',
                    style: TextStyle(fontSize: 12, color: context.textSecondary),
                  ),
                  onChanged: (val) async {
                    final status = await provider.toggleDailyReminder(val);
                    if (!context.mounted) return;

                    if (val && status != NotificationPermissionStatus.granted) {
                      String msg;
                      SnackBarAction? action;

                      switch (status) {
                        case NotificationPermissionStatus.unsupportedPlatform:
                          msg = 'Push notifications are only supported on Android and iOS.';
                          break;
                        case NotificationPermissionStatus.denied:
                          msg = 'Notification permission denied. Please enable it in App Settings.';
                          action = SnackBarAction(
                            label: 'Open Settings',
                            textColor: Colors.white,
                            onPressed: () => NotificationService.instance.openNotificationSettings(),
                          );
                          break;
                        case NotificationPermissionStatus.error:
                          msg = 'Could not initialize notifications. Please restart the app completely.';
                          break;
                        case NotificationPermissionStatus.granted:
                          msg = '';
                          break;
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(msg),
                          backgroundColor: AppColors.warning,
                          action: action,
                          duration: const Duration(seconds: 4),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            val
                                ? 'Daily reminder set for ${provider.reminderHour.toString().padLeft(2, '0')}:${provider.reminderMinute.toString().padLeft(2, '0')}!'
                                : 'Daily reminder turned off.',
                          ),
                          backgroundColor: val ? AppColors.success : Colors.grey.shade700,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                ),
                if (provider.isReminderEnabled) ...[
                  Divider(height: 1, color: context.borderColor),
                  ListTile(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: provider.reminderHour,
                          minute: provider.reminderMinute,
                        ),
                      );
                      if (picked != null) {
                        await provider.updateReminderTime(picked.hour, picked.minute);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Reminder time updated to ${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}',
                              ),
                              backgroundColor: AppColors.primaryBlue,
                            ),
                          );
                        }
                      }
                    },
                    leading: const Icon(Icons.access_time_rounded, color: AppColors.primaryBlue),
                    title: Text(
                      'Reminder Time',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: context.textPrimary),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${provider.reminderHour.toString().padLeft(2, '0')}:${provider.reminderMinute.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          color: AppColors.primaryBlue,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Study & Review Options
          Text(
            'Study & Review',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textPrimary),
          ),
          const SizedBox(height: 10),

          _buildMenuTile(
            context: context,
            icon: Icons.error_outline_rounded,
            color: AppColors.error,
            title: 'Mistake Bank',
            subtitle: '${provider.mistakeIds.length} questions to improve',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MistakeBankScreen()),
              );
            },
          ),
          _buildMenuTile(
            context: context,
            icon: Icons.bookmark_outline_rounded,
            color: AppColors.warning,
            title: 'Saved Questions',
            subtitle: '${provider.bookmarkedIds.length} questions bookmarked',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BookmarksScreen()),
              );
            },
          ),
          _buildMenuTile(
            context: context,
            icon: Icons.style_outlined,
            color: AppColors.accentPurple,
            title: 'Scrum Flashcards',
            subtitle: '13 core definitions & commitments',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FlashcardsScreen()),
              );
            },
          ),
          const SizedBox(height: 16),

          // Legal & About Section
          Text(
            'About & Legal',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textPrimary),
          ),
          const SizedBox(height: 10),

          _buildMenuTile(
            context: context,
            icon: Icons.privacy_tip_outlined,
            color: AppColors.primaryBlue,
            title: 'Privacy Policy',
            subtitle: 'Local storage & Google AdMob data practices',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const LegalInfoScreen(type: LegalDocType.privacyPolicy),
                ),
              );
            },
          ),
          ValueListenableBuilder<bool>(
            valueListenable: AdService.instance.privacyOptionsRequiredNotifier,
            builder: (context, required, _) {
              if (!required) return const SizedBox.shrink();
              return _buildMenuTile(
                context: context,
                icon: Icons.tune_rounded,
                color: AppColors.accentPurple,
                title: 'Ad Privacy Options',
                subtitle: 'Manage your personalized ad consent choices',
                onTap: () async {
                  final formError = await AdService.instance.showPrivacyOptionsForm();
                  if (formError != null && context.mounted) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text('Unable to open privacy options: ${formError.message}'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                  }
                },
              );
            },
          ),
          _buildMenuTile(
            context: context,
            icon: Icons.description_outlined,
            color: AppColors.accentTeal,
            title: 'Terms of Use',
            subtitle: 'Educational usage terms & conditions',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const LegalInfoScreen(type: LegalDocType.termsOfUse),
                ),
              );
            },
          ),
          _buildMenuTile(
            context: context,
            icon: Icons.verified_user_outlined,
            color: const Color(0xFF059669),
            title: 'About & Trademarks',
            subtitle: 'Version 1.0.0 • Scrum.org disclaimer & attributions',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const LegalInfoScreen(type: LegalDocType.disclaimer),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Data & Progress Reset
          Text(
            'Data Management',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textPrimary),
          ),
          const SizedBox(height: 10),

          _buildMenuTile(
            context: context,
            icon: Icons.restart_alt_rounded,
            color: AppColors.error,
            title: 'Reset Study Progress',
            subtitle: 'Clear exam history, scores, and reset progress',
            onTap: () => _showResetConfirmationDialog(context, provider),
          ),
          const SizedBox(height: 16),

          // Subtle Store Trademark Footer
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Text(
              'Scrum Coach v1.0.0\nPSM I™ and Professional Scrum Master™ are registered trademarks of Scrum.org. This app is an independent study tool and is not affiliated with or endorsed by Scrum.org.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                height: 1.45,
                color: context.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _showEditNameDialog(BuildContext context, ExamProvider provider) {
    final controller = TextEditingController(text: provider.userName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Your Display Name',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          maxLength: 32,
          decoration: const InputDecoration(
            hintText: 'Enter your name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await provider.updateUserName(controller.text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickTargetExamDate(BuildContext context, ExamProvider provider) async {
    final now = DateTime.now();
    final initial = provider.examTargetDate ?? now.add(const Duration(days: 14));

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now) ? now : initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 2)),
      helpText: 'SELECT TARGET PSM I EXAM DATE',
    );

    if (picked != null) {
      await provider.updateExamTargetDate(picked);
    }
  }

  void _showResetConfirmationDialog(BuildContext context, ExamProvider provider) {
    bool includeBookmarks = false;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          icon: const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 48),
          title: const Text(
            'Reset Study Progress?',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This action will permanently clear:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const SizedBox(height: 8),
              const Text('• All completed exam & practice history'),
              const Text('• Your Exam Readiness Score (back to 0%)'),
              const Text('• Your Daily Challenge & Study Streak'),
              const Text('• All questions in the Mistake Bank'),
              const SizedBox(height: 12),
              CheckboxListTile(
                value: includeBookmarks,
                onChanged: (val) => setDialogState(() => includeBookmarks = val ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                title: const Text(
                  'Also clear Saved Questions (Bookmarks)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                await provider.resetAllProgress(includeBookmarks: includeBookmarks);
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('All study progress has been reset to 0!'),
                        backgroundColor: AppColors.success,
                        duration: Duration(seconds: 3),
                      ),
                    );
                }
              },
              child: const Text('Reset Progress'),
            ),
          ],
        ),
      ),
    );
  }

  String _getThemeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light theme active';
      case ThemeMode.dark:
        return 'Dark theme active';
      case ThemeMode.system:
        return 'Follows device system settings';
    }
  }

  Widget _buildMenuTile({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.borderColor),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: context.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: context.textSecondary),
        ),
        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.textMuted),
      ),
    );
  }
}
