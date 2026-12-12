import 'package:flutter_test/flutter_test.dart';
import 'package:scrum_exam_prep/models/exam_result.dart';

void main() {
  group('ExamResult model tests', () {
    test('serializes and deserializes accurately via toMap and fromMap', () {
      final now = DateTime(2026, 11, 28, 10, 30);
      final original = ExamResult(
        id: 'res_1',
        title: 'PSM I Full Mock Exam',
        timestamp: now,
        totalQuestions: 80,
        correctCount: 72,
        scorePercentage: 90,
        isPassed: true,
        timeSpentSeconds: 2400,
        topicTotal: {'Scrum Theory': 20, 'Scrum Roles': 20},
        topicCorrect: {'Scrum Theory': 18, 'Scrum Roles': 19},
        userAnswers: {
          'q1': [0],
          'q2': [1, 3],
        },
      );

      final map = original.toMap();
      final decoded = ExamResult.fromMap(map);

      expect(decoded.id, 'res_1');
      expect(decoded.title, 'PSM I Full Mock Exam');
      expect(decoded.timestamp, now);
      expect(decoded.totalQuestions, 80);
      expect(decoded.correctCount, 72);
      expect(decoded.scorePercentage, 90);
      expect(decoded.isPassed, isTrue);
      expect(decoded.timeSpentSeconds, 2400);
      expect(decoded.topicTotal, {'Scrum Theory': 20, 'Scrum Roles': 20});
      expect(decoded.topicCorrect, {'Scrum Theory': 18, 'Scrum Roles': 19});
      expect(decoded.userAnswers, {
        'q1': [0],
        'q2': [1, 3],
      });
    });

    test('uses docId override and safe defaults for missing fields', () {
      final decoded = ExamResult.fromMap({}, 'override_id');

      expect(decoded.id, 'override_id');
      expect(decoded.title, 'PSM I Practice Exam');
      expect(decoded.totalQuestions, 0);
      expect(decoded.correctCount, 0);
      expect(decoded.scorePercentage, 0);
      expect(decoded.isPassed, isFalse);
      expect(decoded.topicTotal, isEmpty);
      expect(decoded.userAnswers, isEmpty);
    });
  });
}
