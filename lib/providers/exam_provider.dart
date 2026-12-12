import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/question.dart';
import '../models/exam_result.dart';
import '../models/exam_set.dart';
import '../services/notification_service.dart';
import '../services/offline_data_service.dart';
import '../services/storage_service.dart';

class ExamProvider extends ChangeNotifier {
  final OfflineDataService _offlineDataService = OfflineDataService();
  final StorageService _storageService = StorageService();

  List<Question> _allQuestions = [];
  List<Question> get allQuestions => _allQuestions;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Bookmarks & Mistakes
  Set<String> _bookmarkedIds = {};
  Set<String> get bookmarkedIds => _bookmarkedIds;

  Set<String> _mistakeIds = {};
  Set<String> get mistakeIds => _mistakeIds;

  // Exam History
  List<ExamResult> _examHistory = [];
  List<ExamResult> get examHistory => _examHistory;

  // Active Exam State
  String _activeTitle = 'PSM I Practice';
  String get activeTitle => _activeTitle;

  List<Question> _activeQuestions = [];
  List<Question> get activeQuestions => _activeQuestions;

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  Question? get currentQuestion =>
      _activeQuestions.isNotEmpty && _currentIndex < _activeQuestions.length
          ? _activeQuestions[_currentIndex]
          : null;

  // questionId -> list of selected indices
  Map<String, List<int>> _userAnswers = {};
  Map<String, List<int>> get userAnswers => _userAnswers;

  // In-session flagged questions
  Set<String> _flaggedIds = {};
  Set<String> get flaggedIds => _flaggedIds;

  // Mode: Practice (instant feedback) vs Exam (timed, submit at end)
  bool _isPracticeMode = false;
  bool get isPracticeMode => _isPracticeMode;

  // For Practice Mode: whether user has tapped "Kiểm tra" for current question
  final Set<String> _checkedQuestionIds = {};
  bool isQuestionChecked(String questionId) => _checkedQuestionIds.contains(questionId);

  // Timer
  int _remainingSeconds = 0;
  int get remainingSeconds => _remainingSeconds;
  int _totalTimeSeconds = 0;
  int get totalTimeSeconds => _totalTimeSeconds;
  DateTime? _sessionStartTime;
  Timer? _timer;
  bool _isTimerActive = false;
  bool get isTimerActive => _isTimerActive;
  bool _isTimeExpired = false;
  bool get isTimeExpired => _isTimeExpired;
  void clearTimeExpired() => _isTimeExpired = false;

  // Last completed result
  ExamResult? _lastExamResult;
  ExamResult? get lastExamResult => _lastExamResult;

  // Initialize Provider
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _storageService.init();
      _bookmarkedIds = _storageService.getBookmarks();
      _mistakeIds = _storageService.getMistakes();
      _examHistory = _storageService.getLocalExamHistory();

      // Load all 1002 authentic questions from bundled offline dataset
      _allQuestions = await _offlineDataService.loadQuestions();

      // Đồng bộ lại lịch nhắc học hàng ngày nếu người dùng đang bật
      if (_storageService.isReminderEnabled()) {
        await NotificationService.instance.scheduleDailyReminder(
          hour: _storageService.getReminderHour(),
          minute: _storageService.getReminderMinute(),
          currentStreak: studyStreak,
          startFromTomorrow: isDailyChallengeCompleted,
        );
      }
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('ExamProvider Init Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Start Exam / Quiz Session ---
  void startExamSession({
    required List<Question> questions,
    required String title,
    required bool isPractice,
    int? timeLimitSeconds,
  }) {
    _stopTimer();
    _activeTitle = title;
    _activeQuestions = List<Question>.from(questions);
    _currentIndex = 0;
    _userAnswers = {};
    _flaggedIds = {};
    _checkedQuestionIds.clear();
    _isPracticeMode = isPractice;
    _lastExamResult = null;
    _isTimeExpired = false;
    _sessionStartTime = DateTime.now();

    if (!isPractice) {
      // Real exam: default 60 minutes for 80 questions, or proportional
      _totalTimeSeconds = timeLimitSeconds ?? (questions.length * 45); // 45s per question
      _remainingSeconds = _totalTimeSeconds;
      _startTimer();
    } else {
      _totalTimeSeconds = 0;
      _remainingSeconds = 0;
    }

    notifyListeners();
  }

  void _startTimer() {
    _isTimerActive = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _stopTimer();
        _isTimeExpired = true;
        notifyListeners();
        submitExam(); // Auto submit when time is up
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    _isTimerActive = false;
  }

  // Navigation
  void goToQuestion(int index) {
    if (index >= 0 && index < _activeQuestions.length) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  void nextQuestion() {
    if (_currentIndex < _activeQuestions.length - 1) {
      _currentIndex++;
      notifyListeners();
    }
  }

  void previousQuestion() {
    if (_currentIndex > 0) {
      _currentIndex--;
      notifyListeners();
    }
  }

  // Answer selection
  void toggleOption(int optionIndex) {
    if (currentQuestion == null) return;
    final qId = currentQuestion!.id;
    final isMulti = currentQuestion!.isMultiSelect;

    final currentSelected = List<int>.from(_userAnswers[qId] ?? []);

    if (isMulti) {
      if (currentSelected.contains(optionIndex)) {
        currentSelected.remove(optionIndex);
      } else {
        currentSelected.add(optionIndex);
      }
    } else {
      currentSelected.clear();
      currentSelected.add(optionIndex);
    }

    _userAnswers[qId] = currentSelected;
    notifyListeners();
  }

  // Check answer for practice mode
  void checkCurrentAnswer() {
    if (currentQuestion == null) return;
    _checkedQuestionIds.add(currentQuestion!.id);

    // If wrong, add to mistakes
    final userSelection = _userAnswers[currentQuestion!.id] ?? [];
    if (!currentQuestion!.isAnswerCorrect(userSelection)) {
      addMistake(currentQuestion!.id);
    } else {
      removeMistake(currentQuestion!.id);
    }

    notifyListeners();
  }

  // Flag & Bookmark
  void toggleFlagCurrent() {
    if (currentQuestion == null) return;
    final qId = currentQuestion!.id;
    if (_flaggedIds.contains(qId)) {
      _flaggedIds.remove(qId);
    } else {
      _flaggedIds.add(qId);
    }
    notifyListeners();
  }

  Future<void> toggleBookmarkCurrent() async {
    if (currentQuestion == null) return;
    await toggleBookmark(currentQuestion!.id);
  }

  Future<void> toggleBookmark(String questionId) async {
    await _storageService.toggleBookmark(questionId);
    _bookmarkedIds = _storageService.getBookmarks();
    notifyListeners();
  }

  Future<void> addMistake(String questionId) async {
    await _storageService.addMistake(questionId);
    _mistakeIds = _storageService.getMistakes();
    notifyListeners();
  }

  Future<void> removeMistake(String questionId) async {
    await _storageService.removeMistake(questionId);
    _mistakeIds = _storageService.getMistakes();
    notifyListeners();
  }

  // Submit Exam
  Future<ExamResult> submitExamSession() => submitExam();
  Future<ExamResult> submitExam() async {
    _stopTimer();

    int correct = 0;
    Map<String, int> topicTotal = {};
    Map<String, int> topicCorrect = {};

    for (var q in _activeQuestions) {
      final userSelected = _userAnswers[q.id] ?? [];
      final isCorrect = q.isAnswerCorrect(userSelected);

      topicTotal[q.topic] = (topicTotal[q.topic] ?? 0) + 1;

      // Extract original question ID if simulated with _c
      final cleanId = q.id.contains('_c') ? q.id.split('_c')[0] : q.id;

      if (isCorrect) {
        correct++;
        topicCorrect[q.topic] = (topicCorrect[q.topic] ?? 0) + 1;
        // If answered correctly in exam, remove from mistake bank
        removeMistake(cleanId);
      } else {
        // Record as mistake
        addMistake(cleanId);
      }
    }

    final total = _activeQuestions.length;
    final percentage = total > 0 ? ((correct / total) * 100).round() : 0;
    final isPassed = percentage >= 85; // Scrum PSM I standard passing score is 85%
    final int timeSpent;
    if (_totalTimeSeconds > 0) {
      timeSpent = (_totalTimeSeconds - _remainingSeconds).clamp(0, _totalTimeSeconds);
    } else if (_sessionStartTime != null) {
      timeSpent = DateTime.now().difference(_sessionStartTime!).inSeconds;
    } else {
      timeSpent = 0;
    }

    final result = ExamResult(
      id: 'result_${DateTime.now().millisecondsSinceEpoch}',
      title: _activeTitle,
      timestamp: DateTime.now(),
      totalQuestions: total,
      correctCount: correct,
      scorePercentage: percentage,
      isPassed: isPassed,
      timeSpentSeconds: timeSpent,
      topicTotal: topicTotal,
      topicCorrect: topicCorrect,
      userAnswers: Map.from(_userAnswers),
    );

    _lastExamResult = result;

    // Save locally
    await _storageService.saveLocalExamResult(result);
    _examHistory = _storageService.getLocalExamHistory();

    // Nếu hoàn thành bài thi Daily Challenge thì cập nhật Streak
    if (_activeTitle.contains('Daily')) {
      await _storageService.recordDailyChallengeCompleted();
      if (_storageService.isReminderEnabled()) {
        await NotificationService.instance.scheduleDailyReminder(
          hour: _storageService.getReminderHour(),
          minute: _storageService.getReminderMinute(),
          currentStreak: studyStreak,
          startFromTomorrow: true,
        );
      }
    }

    notifyListeners();
    return result;
  }

  // Reload questions from offline bundled dataset
  Future<void> refreshQuestions() async {
    _isLoading = true;
    notifyListeners();
    try {
      _allQuestions = await _offlineDataService.loadQuestions();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- PSM I Full Mock Exam Generator (80 questions, 60 minutes) ---
  /// Whether the current question bank has at least 80 unique questions
  bool get hasFullBank => _allQuestions.length >= 80;

  /// Returns 80 questions for PSM I Full Mock Exam.
  /// If the bank has >= 80 questions (e.g. 1000 questions), it picks 80 distinct random questions.
  /// If the bank has < 80 questions (e.g. 30 questions offline), it generates 80 questions
  /// by cycling and shuffling so the user experiences the full 60-minute / 80-question test pacing.
  List<Question> getFullMockExamQuestions({int targetCount = 80}) {
    if (_allQuestions.isEmpty) return [];

    if (_allQuestions.length >= targetCount) {
      final shuffled = List<Question>.from(_allQuestions)..shuffle();
      return shuffled.take(targetCount).toList();
    } else {
      final List<Question> result = [];
      final shuffled = List<Question>.from(_allQuestions)..shuffle();
      int cycle = 0;
      while (result.length < targetCount) {
        for (var q in shuffled) {
          if (result.length >= targetCount) break;
          result.add(Question(
            id: cycle == 0 ? q.id : '${q.id}_c${cycle}_${result.length}',
            question: q.question,
            options: q.options,
            correctAnswers: q.correctAnswers,
            explanation: q.explanation,
            topic: q.topic,
            difficulty: q.difficulty,
          ));
        }
        cycle++;
      }
      return result;
    }
  }

  // --- Computed Analytics ---
  int get readinessScore {
    if (_examHistory.isEmpty) return 0;
    // Average of last 5 tests weighted with overall accuracy
    final recent = _examHistory.take(5).toList();
    final avgScore =
        recent.map((e) => e.scorePercentage).reduce((a, b) => a + b) /
            recent.length;
    // Factor in passing mark 85%
    final readiness = ((avgScore / 85) * 85).clamp(20, 99).round();
    return readiness;
  }

  int get totalQuestionsAnswered => _storageService.getTotalAnswered();
  int get totalQuestionsCorrect => _storageService.getTotalCorrect();

  double get overallAccuracy {
    final total = totalQuestionsAnswered;
    if (total == 0) return 0.0;
    return (totalQuestionsCorrect / total) * 100;
  }

  int get studyStreak => _storageService.getStudyStreak();
  int get longestStreak => _storageService.getLongestStreak();
  bool get isDailyChallengeCompleted => _storageService.isDailyChallengeCompletedToday();
  Set<int> get weeklyCompletedWeekdays => _storageService.getWeeklyCompletedWeekdays();

  /// Sinh ngẫu nhiên 5 câu hỏi cố định cho ngày hôm nay (dùng seed là ngày hiện tại)
  List<Question> getDailyChallengeQuestions({int count = 5}) {
    if (_allQuestions.isEmpty) return [];
    final now = DateTime.now();
    final seed = now.year * 10000 + now.month * 100 + now.day;
    final rand = Random(seed);

    final pool = List<Question>.from(_allQuestions)..shuffle(rand);
    return pool.take(count).toList();
  }

  Future<void> completeDailyChallenge() async {
    await _storageService.recordDailyChallengeCompleted();
    if (_storageService.isReminderEnabled()) {
      await NotificationService.instance.scheduleDailyReminder(
        hour: _storageService.getReminderHour(),
        minute: _storageService.getReminderMinute(),
        currentStreak: studyStreak,
        startFromTomorrow: true,
      );
    }
    notifyListeners();
  }

  // --- User Profile & Exam Countdown ---
  bool get hasCompletedOnboarding => _storageService.hasCompletedOnboarding();

  Future<void> completeOnboarding() async {
    await _storageService.setOnboardingCompleted(true);
    notifyListeners();
  }

  String get userName => _storageService.getUserName();
  DateTime? get examTargetDate => _storageService.getExamTargetDate();

  int? get daysUntilExam {
    final target = examTargetDate;
    if (target == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final examDay = DateTime(target.year, target.month, target.day);
    return examDay.difference(today).inDays;
  }

  Future<void> updateUserName(String name) async {
    await _storageService.setUserName(name);
    notifyListeners();
  }

  Future<void> updateExamTargetDate(DateTime? date) async {
    await _storageService.setExamTargetDate(date);
    notifyListeners();
  }

  // --- Daily Study Reminder ---
  bool get isReminderEnabled => _storageService.isReminderEnabled();
  int get reminderHour => _storageService.getReminderHour();
  int get reminderMinute => _storageService.getReminderMinute();

  Future<NotificationPermissionStatus> toggleDailyReminder(bool enabled) async {
    if (enabled) {
      final status = await NotificationService.instance.requestPermissionsWithStatus();
      if (status != NotificationPermissionStatus.granted) {
        return status;
      }
      await _storageService.setReminderEnabled(true);
      await NotificationService.instance.scheduleDailyReminder(
        hour: reminderHour,
        minute: reminderMinute,
        currentStreak: studyStreak,
        startFromTomorrow: isDailyChallengeCompleted,
      );
    } else {
      await _storageService.setReminderEnabled(false);
      await NotificationService.instance.cancelDailyReminder();
    }
    notifyListeners();
    return NotificationPermissionStatus.granted;
  }

  Future<void> updateReminderTime(int hour, int minute) async {
    await _storageService.setReminderTime(hour, minute);
    if (isReminderEnabled) {
      await NotificationService.instance.scheduleDailyReminder(
        hour: hour,
        minute: minute,
        currentStreak: studyStreak,
        startFromTomorrow: isDailyChallengeCompleted,
      );
    }
    notifyListeners();
  }

  Future<void> sendTestNotification() async {
    await NotificationService.instance.requestPermissions();
    await NotificationService.instance.showTestNotification(
      currentStreak: studyStreak,
    );
  }

  // --- Detailed Exam History Analytics ---
  double get averageScore {
    if (_examHistory.isEmpty) return 0.0;
    final sum = _examHistory.fold<int>(0, (prev, r) => prev + r.scorePercentage);
    return sum / _examHistory.length;
  }

  double get passRate {
    if (_examHistory.isEmpty) return 0.0;
    final passedCount = _examHistory.where((r) => r.isPassed).length;
    return (passedCount / _examHistory.length) * 100;
  }

  int get highestScore {
    if (_examHistory.isEmpty) return 0;
    return _examHistory.map((r) => r.scorePercentage).reduce((a, b) => a > b ? a : b);
  }

  int get lowestScore {
    if (_examHistory.isEmpty) return 0;
    return _examHistory.map((r) => r.scorePercentage).reduce((a, b) => a < b ? a : b);
  }

  int get totalTimeSpentSeconds {
    return _examHistory.fold<int>(0, (prev, r) => prev + r.timeSpentSeconds);
  }

  int get averageTimePerTestSeconds {
    final timed = _examHistory.where((r) => r.timeSpentSeconds > 0).toList();
    if (timed.isEmpty) return 0;
    final totalSec = timed.fold<int>(0, (prev, r) => prev + r.timeSpentSeconds);
    return (totalSec / timed.length).round();
  }

  double get averageTimePerQuestionSeconds {
    final timed = _examHistory.where((r) => r.timeSpentSeconds > 0).toList();
    final totalQuestionsAnsweredInExams =
        timed.fold<int>(0, (prev, r) => prev + r.totalQuestions);
    if (totalQuestionsAnsweredInExams == 0) return 0.0;
    final totalSec = timed.fold<int>(0, (prev, r) => prev + r.timeSpentSeconds);
    return totalSec / totalQuestionsAnsweredInExams;
  }

  Map<String, double> get topicAccuracyHistory {
    Map<String, int> totalByTopic = {};
    Map<String, int> correctByTopic = {};

    for (var result in _examHistory) {
      result.topicTotal.forEach((t, count) {
        totalByTopic[t] = (totalByTopic[t] ?? 0) + count;
      });
      result.topicCorrect.forEach((t, count) {
        correctByTopic[t] = (correctByTopic[t] ?? 0) + count;
      });
    }

    Map<String, double> accuracy = {};
    totalByTopic.forEach((topic, total) {
      final correct = correctByTopic[topic] ?? 0;
      accuracy[topic] = total > 0 ? (correct / total) * 100 : 0.0;
    });
    return accuracy;
  }

  List<Question> getBookmarkedQuestions() {
    return _allQuestions.where((q) => _bookmarkedIds.contains(q.id)).toList();
  }

  List<Question> getMistakeQuestions() {
    return _allQuestions.where((q) => _mistakeIds.contains(q.id)).toList();
  }

  List<Question> getQuestionsByTopic(String topic) {
    return _allQuestions.where((q) => q.topic == topic).toList();
  }

  // --- Exam Sets Partitioning ---
  List<ExamSet> getExamSets({int setSize = 20}) {
    if (_allQuestions.isEmpty) return [];

    final List<ExamSet> sets = [];
    final total = _allQuestions.length;
    final effectiveSize = setSize <= 0 ? 20 : setSize;
    final numSets = (total / effectiveSize).ceil();

    for (int i = 0; i < numSets; i++) {
      final start = i * effectiveSize;
      final end = (start + effectiveSize > total) ? total : start + effectiveSize;
      final setQuestions = _allQuestions.sublist(start, end);

      // PSM I standard: 45s per question
      final minutes = ((setQuestions.length * 45) / 60).ceil();

      sets.add(ExamSet(
        id: 'exam_set_${i + 1}',
        index: i + 1,
        title: 'Mock Exam Set ${i + 1}',
        subtitle: '${setQuestions.length} PSM I questions (Q${start + 1} - $end)',
        questions: setQuestions,
        timeLimitMinutes: minutes,
        timeLimitSeconds: minutes * 60,
      ));
    }

    return sets;
  }

  ExamResult? getBestResultForTitle(String title) {
    final matches = _examHistory.where((r) => r.title == title).toList();
    if (matches.isEmpty) return null;
    matches.sort((a, b) => b.scorePercentage.compareTo(a.scorePercentage));
    return matches.first;
  }

  int getAttemptsForTitle(String title) {
    return _examHistory.where((r) => r.title == title).length;
  }

  /// Reset all study progress (exam history, readiness score, mistake bank, streak)
  Future<void> resetAllProgress({bool includeBookmarks = false}) async {
    _stopTimer();
    await _storageService.clearAllProgress(includeBookmarks: includeBookmarks);
    _examHistory = [];
    _mistakeIds = {};
    if (includeBookmarks) {
      _bookmarkedIds = {};
    }
    _activeQuestions = [];
    _userAnswers = {};
    _flaggedIds = {};
    _checkedQuestionIds.clear();
    _lastExamResult = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}
