import 'package:flutter_test/flutter_test.dart';
import 'package:scrum_exam_prep/models/question.dart';
import 'package:scrum_exam_prep/services/ai_tutor_service.dart';

void main() {
  final tutor = AiTutorService.instance;

  group('AiTutorService tests', () {
    test('maps Daily Scrum question to daily_scrum section', () {
      const q = Question(
        id: '1',
        question: 'Who must attend the Daily Scrum?',
        options: ['Developers', 'CEO', 'Stakeholders'],
        correctAnswers: [0],
        explanation: 'The Daily Scrum is a 15-minute event for the Developers.',
        topic: 'Scrum Events',
      );

      final result = tutor.analyzeQuestion(q);
      expect(result.relatedSectionId, 'daily_scrum');
      expect(result.coreSummary, contains('Developers'));
      expect(result.whyCorrect, q.explanation);
      expect(result.examTakeaway, contains('15-minute'));
    });

    test('maps Product Owner and Increment questions to correct sections', () {
      const poQ = Question(
        id: '2',
        question: 'Who is accountable for maximizing value of the product?',
        options: ['Product Owner', 'Scrum Master'],
        correctAnswers: [0],
        explanation: 'The Product Owner is one person accountable for maximizing value.',
        topic: 'Scrum Roles',
      );
      expect(tutor.analyzeQuestion(poQ).relatedSectionId, 'product_owner');

      const dodQ = Question(
        id: '3',
        question: 'When is an Increment born?',
        options: ['When a Product Backlog item meets the Definition of Done'],
        correctAnswers: [0],
        explanation: 'An Increment is born when a PBI meets DoD.',
        topic: 'Scrum Artifacts',
      );
      expect(tutor.analyzeQuestion(dodQ).relatedSectionId, 'increment');
    });

    test('generates specific trap analysis for multi-select and true/false', () {
      const multiQ = Question(
        id: '4',
        question: 'Select two pillars of Empiricism.',
        options: ['Transparency', 'Speed', 'Inspection', 'Budget'],
        correctAnswers: [0, 2],
        explanation: '',
        topic: 'Scrum Theory',
      );
      final multiRes = tutor.analyzeQuestion(multiQ);
      expect(multiRes.coreSummary, contains('multi-select'));
      expect(multiRes.trapExplanation, contains('multi-select'));
      expect(multiRes.whyCorrect, isNotEmpty);

      const tfQ = Question(
        id: '5',
        question: 'Scrum is a methodology.',
        options: ['TRUE', 'FALSE'],
        correctAnswers: [1],
        explanation: 'Scrum is a framework.',
        topic: 'Scrum Theory',
      );
      final tfRes = tutor.analyzeQuestion(tfQ);
      expect(tfRes.trapExplanation, contains('True/False'));
    });
  });
}
