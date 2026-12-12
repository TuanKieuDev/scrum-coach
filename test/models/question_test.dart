import 'package:flutter_test/flutter_test.dart';
import 'package:scrum_exam_prep/models/question.dart';

void main() {
  group('Question model tests', () {
    test('parses standard Question.fromMap and round-trips via toMap', () {
      final map = {
        'id': 'q1',
        'question': 'What is the timebox for Daily Scrum?',
        'options': ['15 minutes', '30 minutes', '1 hour', '4 hours'],
        'correctAnswers': [0],
        'explanation': 'Daily Scrum is a 15-minute event for Developers.',
        'topic': 'Scrum Events',
        'difficulty': 'easy',
      };

      final q = Question.fromMap(map);
      expect(q.id, 'q1');
      expect(q.question, 'What is the timebox for Daily Scrum?');
      expect(q.options.length, 4);
      expect(q.correctAnswers, [0]);
      expect(q.isMultiSelect, isFalse);
      expect(q.topic, 'Scrum Events');
      expect(q.difficulty, 'easy');
      expect(q.toMap(), map);
    });

    test('normalizes letter answers and 1-based indices to 0-based', () {
      final letterQ = Question.fromMap({
        'id': 'q2',
        'question': 'Select two Scrum Values',
        'options': ['Focus', 'Speed', 'Courage', 'Silence'],
        'correctAnswers': ['A', 'C'],
        'topic': 'Theory',
      });
      expect(letterQ.correctAnswers, [0, 2]);
      expect(letterQ.isMultiSelect, isTrue);
      expect(letterQ.topic, 'Scrum Theory');

      final oneBasedQ = Question.fromMap({
        'id': 'q3',
        'question': '1-based index question',
        'options': ['Opt 1', 'Opt 2', 'Opt 3', 'Opt 4'],
        'correctAnswers': [2, 4],
      });
      expect(oneBasedQ.correctAnswers, [1, 3]);
    });

    test('preserves 0-based indices that do not contain 0 (e.g. [1] or [3])', () {
      final falseQ = Question.fromMap({
        'id': '72703002',
        'question': 'True/False question where FALSE (index 1) is correct',
        'options': ['TRUE', 'FALSE'],
        'correctAnswers': [1],
      });
      expect(falseQ.correctAnswers, [1]);

      final pillarQ = Question.fromMap({
        'id': '75612288',
        'question': 'Which are the three pillars of empiricism?',
        'options': ['A', 'B', 'C', 'Inspection, Transparency, Adaptation.', 'E'],
        'correctAnswers': [3],
      });
      expect(pillarQ.correctAnswers, [3]);
    });

    test('normalizes topics correctly across domains', () {
      expect(
        Question.fromMap({'question': 'q', 'options': ['a'], 'topic': 'Product Owner'}).topic,
        'Scrum Roles',
      );
      expect(
        Question.fromMap({'question': 'q', 'options': ['a'], 'topic': 'Sprint Planning'}).topic,
        'Scrum Events',
      );
      expect(
        Question.fromMap({'question': 'q', 'options': ['a'], 'topic': 'Product Backlog'}).topic,
        'Scrum Artifacts',
      );
      expect(
        Question.fromMap({'question': 'q', 'options': ['a'], 'topic': 'Empiricism'}).topic,
        'Scrum Theory',
      );
    });

    test('isAnswerCorrect validates single and order-independent multi-select', () {
      const q = Question(
        id: 'q4',
        question: 'Select two',
        options: ['A', 'B', 'C', 'D'],
        correctAnswers: [0, 2],
        explanation: 'Exp',
        topic: 'Scrum Theory',
      );

      expect(q.isAnswerCorrect([0, 2]), isTrue);
      expect(q.isAnswerCorrect([2, 0]), isTrue);
      expect(q.isAnswerCorrect([0]), isFalse);
      expect(q.isAnswerCorrect([0, 1]), isFalse);
      expect(q.isAnswerCorrect([0, 1, 2]), isFalse);
    });
  });
}
