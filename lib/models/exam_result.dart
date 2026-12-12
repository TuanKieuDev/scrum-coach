class ExamResult {
  final String id;
  final String title;
  final DateTime timestamp;
  final int totalQuestions;
  final int correctCount;
  final int scorePercentage;
  final bool isPassed;
  final int timeSpentSeconds; // in seconds
  final Map<String, int> topicTotal;
  final Map<String, int> topicCorrect;
  final Map<String, List<int>> userAnswers; // questionId -> selected answer indices

  ExamResult({
    required this.id,
    required this.title,
    required this.timestamp,
    required this.totalQuestions,
    required this.correctCount,
    required this.scorePercentage,
    required this.isPassed,
    required this.timeSpentSeconds,
    required this.topicTotal,
    required this.topicCorrect,
    required this.userAnswers,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'timestamp': timestamp.toIso8601String(),
      'totalQuestions': totalQuestions,
      'correctCount': correctCount,
      'scorePercentage': scorePercentage,
      'isPassed': isPassed,
      'timeSpentSeconds': timeSpentSeconds,
      'topicTotal': topicTotal,
      'topicCorrect': topicCorrect,
      'userAnswers': userAnswers.map((k, v) => MapEntry(k, v)),
    };
  }

  factory ExamResult.fromMap(Map<String, dynamic> map, [String? docId]) {
    return ExamResult(
      id: docId ?? map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? 'PSM I Practice Exam',
      timestamp: map['timestamp'] != null
          ? DateTime.tryParse(map['timestamp']) ?? DateTime.now()
          : DateTime.now(),
      totalQuestions: (map['totalQuestions'] as num?)?.toInt() ?? 0,
      correctCount: (map['correctCount'] as num?)?.toInt() ?? 0,
      scorePercentage: (map['scorePercentage'] as num?)?.toInt() ?? 0,
      isPassed: map['isPassed'] == true,
      timeSpentSeconds: (map['timeSpentSeconds'] as num?)?.toInt() ?? 0,
      topicTotal: Map<String, int>.from(map['topicTotal'] ?? {}),
      topicCorrect: Map<String, int>.from(map['topicCorrect'] ?? {}),
      userAnswers: (map['userAnswers'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(
              k,
              (v as List<dynamic>).map((e) => (e as num).toInt()).toList(),
            ),
          ) ??
          {},
    );
  }
}
