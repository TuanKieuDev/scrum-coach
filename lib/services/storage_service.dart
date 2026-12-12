import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/exam_result.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // --- Bookmarks ---
  Set<String> getBookmarks() {
    final list = _prefs?.getStringList('bookmarked_questions') ?? [];
    return list.toSet();
  }

  Future<void> toggleBookmark(String questionId) async {
    final bookmarks = getBookmarks();
    if (bookmarks.contains(questionId)) {
      bookmarks.remove(questionId);
    } else {
      bookmarks.add(questionId);
    }
    await _prefs?.setStringList('bookmarked_questions', bookmarks.toList());
  }

  bool isBookmarked(String questionId) {
    return getBookmarks().contains(questionId);
  }

  // --- Mistake Bank ---
  Set<String> getMistakes() {
    final list = _prefs?.getStringList('mistake_questions') ?? [];
    return list.toSet();
  }

  Future<void> addMistake(String questionId) async {
    final mistakes = getMistakes();
    mistakes.add(questionId);
    await _prefs?.setStringList('mistake_questions', mistakes.toList());
  }

  Future<void> removeMistake(String questionId) async {
    final mistakes = getMistakes();
    mistakes.remove(questionId);
    await _prefs?.setStringList('mistake_questions', mistakes.toList());
  }

  // --- Exam History (Local storage fallback) ---
  List<ExamResult> getLocalExamHistory() {
    final raw = _prefs?.getStringList('local_exam_history') ?? [];
    return raw.map((item) {
      try {
        final map = jsonDecode(item) as Map<String, dynamic>;
        return ExamResult.fromMap(map);
      } catch (e) {
        return null;
      }
    }).whereType<ExamResult>().toList();
  }

  Future<void> saveLocalExamResult(ExamResult result) async {
    final history = getLocalExamHistory();
    history.insert(0, result);
    // Keep last 30
    final limited = history.take(30).map((r) => jsonEncode(r.toMap())).toList();
    await _prefs?.setStringList('local_exam_history', limited);
    
    // Update total stats
    await incrementTotalAnswered(result.totalQuestions);
    await incrementTotalCorrect(result.correctCount);
  }

  // --- Overall Statistics ---
  int getTotalAnswered() => _prefs?.getInt('stat_total_answered') ?? 0;
  Future<void> incrementTotalAnswered(int count) async {
    final current = getTotalAnswered();
    await _prefs?.setInt('stat_total_answered', current + count);
  }

  int getTotalCorrect() => _prefs?.getInt('stat_total_correct') ?? 0;
  Future<void> incrementTotalCorrect(int count) async {
    final current = getTotalCorrect();
    await _prefs?.setInt('stat_total_correct', current + count);
  }

  // --- Daily Challenge & Study Streak ---
  String _formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  String get _todayStr => _formatDate(DateTime.now());
  String get _yesterdayStr => _formatDate(DateTime.now().subtract(const Duration(days: 1)));

  bool isDailyChallengeCompletedToday() {
    final lastDate = _prefs?.getString('last_daily_challenge_date');
    return lastDate == _todayStr;
  }

  int getStudyStreak() {
    final lastDate = _prefs?.getString('last_daily_challenge_date');
    if (lastDate == null) return 0;

    // Nếu hôm nay đã làm -> giữ streak
    if (lastDate == _todayStr) {
      return _prefs?.getInt('study_streak_days') ?? 1;
    }
    // Nếu hôm qua đã làm -> streak vẫn còn hiệu lực để hoàn thành hôm nay
    if (lastDate == _yesterdayStr) {
      return _prefs?.getInt('study_streak_days') ?? 1;
    }
    // Nếu quá 1 ngày -> streak bị gãy (0)
    return 0;
  }

  int getLongestStreak() => _prefs?.getInt('longest_streak_days') ?? getStudyStreak();

  List<String> getCompletedDatesHistory() {
    return _prefs?.getStringList('completed_dates_history') ?? [];
  }

  /// Trả về tập hợp các thứ trong tuần hiện tại (1: Thứ 2 ... 7: Chủ nhật) đã hoàn thành
  Set<int> getWeeklyCompletedWeekdays() {
    final now = DateTime.now();
    // Thứ 2 của tuần hiện tại
    final monday = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    final history = getCompletedDatesHistory().toSet();

    final result = <int>{};
    for (int i = 0; i < 7; i++) {
      final day = monday.add(Duration(days: i));
      final dateStr = _formatDate(day);
      if (history.contains(dateStr)) {
        result.add(day.weekday); // 1 = Monday, ..., 7 = Sunday
      }
    }
    return result;
  }

  Future<void> recordDailyChallengeCompleted() async {
    final today = _todayStr;
    final lastDate = _prefs?.getString('last_daily_challenge_date');

    if (lastDate == today) return; // Đã ghi nhận hôm nay rồi

    int currentStreak = getStudyStreak();
    if (lastDate == _yesterdayStr) {
      currentStreak += 1;
    } else {
      currentStreak = 1;
    }

    await _prefs?.setString('last_daily_challenge_date', today);
    await _prefs?.setInt('study_streak_days', currentStreak);

    final longest = _prefs?.getInt('longest_streak_days') ?? 0;
    if (currentStreak > longest) {
      await _prefs?.setInt('longest_streak_days', currentStreak);
    }

    final history = getCompletedDatesHistory();
    if (!history.contains(today)) {
      history.add(today);
      await _prefs?.setStringList('completed_dates_history', history);
    }
  }

  int getDailyTarget() => _prefs?.getInt('daily_target') ?? 20;
  Future<void> setDailyTarget(int target) async {
    await _prefs?.setInt('daily_target', target);
  }

  // --- Onboarding ---
  bool hasCompletedOnboarding() => _prefs?.getBool('has_completed_onboarding') ?? false;
  Future<void> setOnboardingCompleted(bool completed) async {
    await _prefs?.setBool('has_completed_onboarding', completed);
  }

  // --- User Profile & Target Exam Date ---
  String getUserName() => _prefs?.getString('user_display_name') ?? 'Scrum Candidate';
  Future<void> setUserName(String name) async {
    final trimmed = name.trim();
    await _prefs?.setString('user_display_name', trimmed.isEmpty ? 'Scrum Candidate' : trimmed);
  }

  DateTime? getExamTargetDate() {
    final raw = _prefs?.getString('exam_target_date');
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> setExamTargetDate(DateTime? date) async {
    if (date == null) {
      await _prefs?.remove('exam_target_date');
    } else {
      await _prefs?.setString('exam_target_date', date.toIso8601String());
    }
  }

  // --- Daily Reminder Settings ---
  bool isReminderEnabled() => _prefs?.getBool('daily_reminder_enabled') ?? false;
  Future<void> setReminderEnabled(bool enabled) async {
    await _prefs?.setBool('daily_reminder_enabled', enabled);
  }

  int getReminderHour() => _prefs?.getInt('daily_reminder_hour') ?? 20;
  int getReminderMinute() => _prefs?.getInt('daily_reminder_minute') ?? 0;
  Future<void> setReminderTime(int hour, int minute) async {
    await _prefs?.setInt('daily_reminder_hour', hour);
    await _prefs?.setInt('daily_reminder_minute', minute);
  }

  // --- Theme Mode ---
  String getThemeMode() => _prefs?.getString('app_theme_mode') ?? 'system';
  Future<void> setThemeMode(String mode) async {
    await _prefs?.setString('app_theme_mode', mode);
  }

  // --- Reset All Progress ---
  Future<void> clearAllProgress({bool includeBookmarks = false}) async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.remove('local_exam_history');
    await _prefs!.remove('mistake_questions');
    await _prefs!.remove('stat_total_answered');
    await _prefs!.remove('stat_total_correct');
    await _prefs!.remove('last_daily_challenge_date');
    await _prefs!.remove('study_streak_days');
    await _prefs!.remove('longest_streak_days');
    await _prefs!.remove('completed_dates_history');
    if (includeBookmarks) {
      await _prefs!.remove('bookmarked_questions');
    }
  }
}
