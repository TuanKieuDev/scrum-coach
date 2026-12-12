import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:scrum_exam_prep/models/exam_result.dart';
import 'package:scrum_exam_prep/services/storage_service.dart';

void main() {
  late StorageService storage;

  String formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
    await storage.init();
  });

  group('StorageService bookmarks & mistakes', () {
    test('toggles bookmarks and tracks state', () async {
      expect(storage.isBookmarked('q1'), isFalse);

      await storage.toggleBookmark('q1');
      expect(storage.isBookmarked('q1'), isTrue);
      expect(storage.getBookmarks(), {'q1'});

      await storage.toggleBookmark('q1');
      expect(storage.isBookmarked('q1'), isFalse);
      expect(storage.getBookmarks(), isEmpty);
    });

    test('adds and removes mistakes', () async {
      await storage.addMistake('q10');
      await storage.addMistake('q20');
      expect(storage.getMistakes(), {'q10', 'q20'});

      await storage.removeMistake('q10');
      expect(storage.getMistakes(), {'q20'});
    });
  });

  group('StorageService exam history & reset', () {
    test('saves exam results, updates totals, and clears progress cleanly', () async {
      final result = ExamResult(
        id: 'r1',
        title: 'Quick 10',
        timestamp: DateTime.now(),
        totalQuestions: 10,
        correctCount: 9,
        scorePercentage: 90,
        isPassed: true,
        timeSpentSeconds: 120,
        topicTotal: {'Scrum Theory': 10},
        topicCorrect: {'Scrum Theory': 9},
        userAnswers: {},
      );

      await storage.toggleBookmark('bm1');
      await storage.addMistake('m1');
      await storage.saveLocalExamResult(result);

      expect(storage.getLocalExamHistory().length, 1);
      expect(storage.getTotalAnswered(), 10);
      expect(storage.getTotalCorrect(), 9);

      // Reset keeping bookmarks
      await storage.clearAllProgress(includeBookmarks: false);
      expect(storage.getLocalExamHistory(), isEmpty);
      expect(storage.getMistakes(), isEmpty);
      expect(storage.getTotalAnswered(), 0);
      expect(storage.getTotalCorrect(), 0);
      expect(storage.getBookmarks(), {'bm1'});

      // Reset including bookmarks
      await storage.clearAllProgress(includeBookmarks: true);
      expect(storage.getBookmarks(), isEmpty);
    });
  });

  group('StorageService daily challenge & streak', () {
    test('starts streak at 1 when never completed before', () async {
      expect(storage.isDailyChallengeCompletedToday(), isFalse);
      expect(storage.getStudyStreak(), 0);

      await storage.recordDailyChallengeCompleted();

      expect(storage.isDailyChallengeCompletedToday(), isTrue);
      expect(storage.getStudyStreak(), 1);
      expect(storage.getLongestStreak(), 1);
      expect(storage.getWeeklyCompletedWeekdays(), contains(DateTime.now().weekday));

      // Calling again on same day does not double-increment
      await storage.recordDailyChallengeCompleted();
      expect(storage.getStudyStreak(), 1);
    });

    test('increments streak when yesterday was completed', () async {
      final yesterday = formatDate(DateTime.now().subtract(const Duration(days: 1)));
      SharedPreferences.setMockInitialValues({
        'last_daily_challenge_date': yesterday,
        'study_streak_days': 4,
        'longest_streak_days': 4,
      });
      await storage.init();

      expect(storage.getStudyStreak(), 4);
      expect(storage.isDailyChallengeCompletedToday(), isFalse);

      await storage.recordDailyChallengeCompleted();
      expect(storage.getStudyStreak(), 5);
      expect(storage.getLongestStreak(), 5);
    });

    test('resets broken streak (>1 day gap) to 0 and restarts at 1 on completion', () async {
      final threeDaysAgo = formatDate(DateTime.now().subtract(const Duration(days: 3)));
      SharedPreferences.setMockInitialValues({
        'last_daily_challenge_date': threeDaysAgo,
        'study_streak_days': 7,
        'longest_streak_days': 7,
      });
      await storage.init();

      expect(storage.getStudyStreak(), 0);

      await storage.recordDailyChallengeCompleted();
      expect(storage.getStudyStreak(), 1);
      expect(storage.getLongestStreak(), 7);
    });

    test('persists onboarding, display name, and target exam date', () async {
      expect(storage.hasCompletedOnboarding(), isFalse);
      await storage.setOnboardingCompleted(true);
      expect(storage.hasCompletedOnboarding(), isTrue);

      expect(storage.getUserName(), 'Scrum Candidate');
      await storage.setUserName('Tuan');
      expect(storage.getUserName(), 'Tuan');

      expect(storage.getExamTargetDate(), isNull);
      final target = DateTime(2027, 1, 15);
      await storage.setExamTargetDate(target);
      expect(storage.getExamTargetDate(), target);
    });
  });
}
