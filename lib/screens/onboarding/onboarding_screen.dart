import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/exam_provider.dart';
import '../../utils/app_colors.dart';
import '../main_navigation_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

enum _ExamDatePreset { twoWeeks, oneMonth, custom, none }

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();

  int _currentPage = 0;
  _ExamDatePreset _selectedPreset = _ExamDatePreset.twoWeeks;
  DateTime? _customExamDate;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  bool _isSaving = false;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  DateTime? _resolveSelectedExamDate() {
    final now = DateTime.now();
    switch (_selectedPreset) {
      case _ExamDatePreset.twoWeeks:
        return DateTime(now.year, now.month, now.day).add(const Duration(days: 14));
      case _ExamDatePreset.oneMonth:
        return DateTime(now.year, now.month, now.day).add(const Duration(days: 30));
      case _ExamDatePreset.custom:
        return _customExamDate;
      case _ExamDatePreset.none:
        return null;
    }
  }

  Future<void> _finishOnboarding({required bool enableReminder}) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final provider = context.read<ExamProvider>();

    // Save optional display name
    if (_nameController.text.trim().isNotEmpty) {
      await provider.updateUserName(_nameController.text.trim());
    }

    // Save target exam date
    await provider.updateExamTargetDate(_resolveSelectedExamDate());

    // Configure daily reminder if requested
    if (enableReminder) {
      await provider.updateReminderTime(_reminderTime.hour, _reminderTime.minute);
      await provider.toggleDailyReminder(true);
    }

    await provider.completeOnboarding();

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
    );
  }

  Future<void> _skipOnboarding() async {
    final provider = context.read<ExamProvider>();
    await provider.completeOnboarding();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
    );
  }

  void _nextPage() {
    FocusScope.of(context).unfocus();
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top Progress Indicator + Skip Button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(3, (index) {
                      final isActive = index == _currentPage;
                      final isDone = index < _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(right: 6),
                        height: 7,
                        width: isActive ? 28 : 10,
                        decoration: BoxDecoration(
                          color: isActive || isDone
                              ? AppColors.primaryBlue
                              : (isDark ? Colors.white24 : Colors.black12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  TextButton(
                    onPressed: _isSaving ? null : _skipOnboarding,
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: context.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 3 Onboarding Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (idx) {
                  FocusScope.of(context).unfocus();
                  setState(() => _currentPage = idx);
                },
                children: [
                  _buildWelcomeStep(context, isDark),
                  _buildGoalStep(context, isDark),
                  _buildReminderStep(context, isDark),
                ],
              ),
            ),

            // Bottom Navigation / Action Footer
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: _currentPage < 2
                  ? SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _nextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          _currentPage == 0 ? 'Get Started' : 'Continue',
                          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isSaving ? null : () => _finishOnboarding(enableReminder: true),
                            icon: const Icon(Icons.notifications_active_rounded, size: 20),
                            label: const Text(
                              'Enable Reminder & Start',
                              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: _isSaving ? null : () => _finishOnboarding(enableReminder: false),
                          child: Text(
                            'Maybe Later, Start Studying',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: context.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // --- STEP 1: WELCOME ---
  Widget _buildWelcomeStep(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withValues(alpha: 0.28),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset(
                'assets/icon/app_icon.png',
                width: 112,
                height: 112,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Welcome to Scrum Coach',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Master the 2020 Scrum Guide and pass the PSM I™ assessment (85%+) with confidence.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: context.textSecondary,
            ),
          ),
          const SizedBox(height: 28),
          _buildHighlightTile(
            context,
            icon: Icons.fact_check_rounded,
            color: AppColors.primaryBlue,
            title: '1,000+ Realistic Questions',
            subtitle: 'Single-choice, multi-select, and True/False items modeled on real exam difficulty.',
          ),
          const SizedBox(height: 12),
          _buildHighlightTile(
            context,
            icon: Icons.tips_and_updates_rounded,
            color: const Color(0xFF059669),
            title: '2020 Scrum Guide & Trap Alerts',
            subtitle: 'Spot classic wording traps and cross-reference official Scrum Guide rules instantly.',
          ),
          const SizedBox(height: 12),
          _buildHighlightTile(
            context,
            icon: Icons.speed_rounded,
            color: AppColors.accentPurple,
            title: 'Readiness & Pace Analytics',
            subtitle: 'Build the 45-second/question instinct and automatically drill your Mistake Bank.',
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    color: context.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- STEP 2: GOAL & EXAM DATE ---
  Widget _buildGoalStep(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.flag_rounded, color: AppColors.primaryBlue, size: 30),
          ),
          const SizedBox(height: 18),
          Text(
            'Personalize Your Study Plan',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Set your name and target exam date so we can track your countdown.',
            style: TextStyle(
              fontSize: 13.5,
              height: 1.4,
              color: context.textSecondary,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'What should we call you? (Optional)',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'e.g. Alex, Scrum Candidate...',
              prefixIcon: const Icon(Icons.person_outline_rounded),
              filled: true,
              fillColor: context.surfaceColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: context.borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: context.borderColor),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'When is your PSM I exam?',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          _buildPresetOption(
            context,
            preset: _ExamDatePreset.twoWeeks,
            icon: Icons.bolt_rounded,
            title: 'In 2 Weeks (Focused Sprint)',
            subtitle: 'Ideal intensive schedule • 14 days countdown',
          ),
          const SizedBox(height: 10),
          _buildPresetOption(
            context,
            preset: _ExamDatePreset.oneMonth,
            icon: Icons.calendar_month_rounded,
            title: 'In 1 Month (Steady Pace)',
            subtitle: 'Comfortable daily study • 30 days countdown',
          ),
          const SizedBox(height: 10),
          _buildPresetOption(
            context,
            preset: _ExamDatePreset.custom,
            icon: Icons.edit_calendar_rounded,
            title: _customExamDate != null
                ? 'Target Date: ${DateFormat('MMM d, yyyy').format(_customExamDate!)}'
                : 'Pick a Specific Date',
            subtitle: 'Choose your booked exam date on the calendar',
            onTapOverride: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: _customExamDate ?? now.add(const Duration(days: 21)),
                firstDate: now,
                lastDate: now.add(const Duration(days: 365 * 2)),
              );
              if (picked != null) {
                setState(() {
                  _customExamDate = picked;
                  _selectedPreset = _ExamDatePreset.custom;
                });
              }
            },
          ),
          const SizedBox(height: 10),
          _buildPresetOption(
            context,
            preset: _ExamDatePreset.none,
            icon: Icons.explore_outlined,
            title: 'Not Scheduled Yet',
            subtitle: 'I\'m exploring and studying at my own pace',
          ),
        ],
      ),
    );
  }

  Widget _buildPresetOption(
    BuildContext context, {
    required _ExamDatePreset preset,
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTapOverride,
  }) {
    final isSelected = _selectedPreset == preset;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTapOverride ?? () => setState(() => _selectedPreset = preset),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryBlue.withValues(alpha: context.isDarkMode ? 0.20 : 0.08)
              : context.surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primaryBlue : context.borderColor,
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primaryBlue : context.textSecondary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? AppColors.primaryBlue : context.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? AppColors.primaryBlue : context.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // --- STEP 3: DAILY REMINDER ---
  Widget _buildReminderStep(BuildContext context, bool isDark) {
    final formattedTime =
        '${_reminderTime.hour.toString().padLeft(2, '0')}:${_reminderTime.minute.toString().padLeft(2, '0')}';

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Text('🔥', style: TextStyle(fontSize: 42)),
          ),
          const SizedBox(height: 24),
          Text(
            'Build a 5-Minute Daily Habit',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Candidates who complete a quick 5-question Daily Challenge every day are significantly more likely to score above 85%.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: context.textSecondary,
            ),
          ),
          const SizedBox(height: 28),
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: _reminderTime,
              );
              if (picked != null) {
                setState(() => _reminderTime = picked);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: context.surfaceColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.primaryBlue.withValues(alpha: 0.35),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.alarm_rounded, color: AppColors.primaryBlue, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily Study Time',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Tap to choose your preferred time',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      formattedTime,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline_rounded, size: 14, color: context.textMuted),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '100% local reminders. Change or turn off anytime in Profile.',
                  style: TextStyle(fontSize: 12, color: context.textMuted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
