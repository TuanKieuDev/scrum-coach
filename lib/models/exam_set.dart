import 'question.dart';

class ExamSet {
  final String id;
  final int index;
  final String title;
  final String subtitle;
  final List<Question> questions;
  final int timeLimitMinutes;
  final int timeLimitSeconds;

  const ExamSet({
    required this.id,
    required this.index,
    required this.title,
    required this.subtitle,
    required this.questions,
    required this.timeLimitMinutes,
    required this.timeLimitSeconds,
  });

  int get questionCount => questions.length;
}

