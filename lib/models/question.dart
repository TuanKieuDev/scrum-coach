class Question {
  final String id;
  final String question;
  final List<String> options;
  final List<int> correctAnswers; // 0-based indices
  final String explanation;
  final String topic; // 'Scrum Theory', 'Scrum Roles', 'Scrum Events', 'Scrum Artifacts'
  final String difficulty; // 'easy', 'medium', 'hard'

  const Question({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswers,
    required this.explanation,
    required this.topic,
    this.difficulty = 'medium',
  });

  bool get isMultiSelect => correctAnswers.length > 1;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'options': options,
      'correctAnswers': correctAnswers,
      'explanation': explanation,
      'topic': topic,
      'difficulty': difficulty,
    };
  }

  factory Question.fromMap(Map<String, dynamic> map, [String? docId]) {
    // 1. Question text
    final qText = map['question'] ??
        map['text'] ??
        map['title'] ??
        map['content'] ??
        map['questionText'] ??
        map['cau_hoi'] ??
        map['cauHoi'] ??
        map['name'] ??
        '';

    // 2. Options list
    List<String> parsedOptions = [];
    final rawOptions = map['options'] ??
        map['answers'] ??
        map['choices'] ??
        map['dap_an'] ??
        map['dapAn'] ??
        map['optionsList'];

    if (rawOptions is List) {
      parsedOptions = rawOptions.map((e) => e.toString().trim()).toList();
    } else if (rawOptions is Map) {
      // Map e.g. {'A': '...', 'B': '...'} or {'1': '...', '2': '...'}
      final sortedKeys = rawOptions.keys.toList()..sort();
      parsedOptions = sortedKeys.map((k) => rawOptions[k].toString().trim()).toList();
    } else {
      // Check for optionA, optionB, optionC, optionD or a, b, c, d
      for (final prefix in ['option', 'choice', 'ans', 'dapan']) {
        if (map.containsKey('${prefix}A') ||
            map.containsKey('${prefix}_a') ||
            map.containsKey('${prefix}1')) {
          for (final letter in ['A', 'B', 'C', 'D', 'E', 'F']) {
            final val = map['$prefix$letter'] ??
                map['${prefix}_$letter'] ??
                map['${prefix}_${letter.toLowerCase()}'];
            if (val != null) parsedOptions.add(val.toString().trim());
          }
          if (parsedOptions.isEmpty) {
            for (var i = 1; i <= 6; i++) {
              final val = map['$prefix$i'] ?? map['${prefix}_$i'];
              if (val != null) parsedOptions.add(val.toString().trim());
            }
          }
          break;
        }
      }
      if (parsedOptions.isEmpty) {
        for (final letter in ['a', 'b', 'c', 'd', 'e']) {
          if (map.containsKey(letter)) {
            parsedOptions.add(map[letter].toString().trim());
          }
        }
      }
    }

    // 3. Correct answers (indices 0, 1, ...)
    List<int> parsedCorrect = [];
    final rawCorrect = map['correctAnswers'] ??
        map['correct_answers'] ??
        map['correctAnswer'] ??
        map['correct_answer'] ??
        map['correct'] ??
        map['answer'] ??
        map['right_answer'] ??
        map['dap_an_dung'] ??
        map['dapAnDung'];

    if (rawCorrect is List) {
      for (var item in rawCorrect) {
        if (item is num) {
          parsedCorrect.add(item.toInt());
        } else if (item is String) {
          final trimmed = item.trim();
          final asNum = int.tryParse(trimmed);
          if (asNum != null) {
            parsedCorrect.add(asNum);
          } else if (trimmed.length == 1) {
            final code = trimmed.toUpperCase().codeUnitAt(0);
            if (code >= 65 && code <= 90) {
              parsedCorrect.add(code - 65); // 'A' -> 0, 'B' -> 1...
            }
          } else {
            final idx = parsedOptions.indexOf(trimmed);
            if (idx != -1) parsedCorrect.add(idx);
          }
        }
      }
    } else if (rawCorrect is num) {
      parsedCorrect.add(rawCorrect.toInt());
    } else if (rawCorrect is String) {
      final trimmed = rawCorrect.trim();
      final asNum = int.tryParse(trimmed);
      if (asNum != null) {
        parsedCorrect.add(asNum);
      } else if (trimmed.length == 1) {
        final code = trimmed.toUpperCase().codeUnitAt(0);
        if (code >= 65 && code <= 90) {
          parsedCorrect.add(code - 65);
        }
      } else {
        final idx = parsedOptions.indexOf(trimmed);
        if (idx != -1) parsedCorrect.add(idx);
      }
    }

    // Only adjust if indices are genuinely 1-based (contains options.length, which is out of 0-based bounds)
    if (parsedCorrect.isNotEmpty &&
        parsedCorrect.contains(parsedOptions.length) &&
        parsedCorrect.every((i) => i >= 1 && i <= parsedOptions.length) &&
        !parsedCorrect.contains(0)) {
      parsedCorrect = parsedCorrect.map((i) => i - 1).toList();
    }

    // Fallback if empty
    if (parsedCorrect.isEmpty && parsedOptions.isNotEmpty) {
      parsedCorrect = [0];
    }

    // 4. Explanation
    final expl = map['explanation'] ??
        map['explain'] ??
        map['description'] ??
        map['solution'] ??
        map['giai_thich'] ??
        map['giaiThich'] ??
        '';

    // 5. Topic
    final rawTopic = map['topic'] ??
        map['category'] ??
        map['domain'] ??
        map['tag'] ??
        map['chu_de'] ??
        map['chuDe'] ??
        'Scrum Theory';

    String normalizedTopic = 'Scrum Theory';
    final topicLower = rawTopic.toString().toLowerCase();
    if (topicLower.contains('role') ||
        topicLower.contains('accountability') ||
        topicLower.contains('master') ||
        topicLower.contains('owner') ||
        topicLower.contains('vai tro') ||
        topicLower.contains('trach nhiem')) {
      normalizedTopic = 'Scrum Roles';
    } else if (topicLower.contains('event') ||
        topicLower.contains('ceremon') ||
        topicLower.contains('planning') ||
        topicLower.contains('sprint') ||
        topicLower.contains('su kien')) {
      normalizedTopic = 'Scrum Events';
    } else if (topicLower.contains('artifact') ||
        topicLower.contains('backlog') ||
        topicLower.contains('increment') ||
        topicLower.contains('tao tac')) {
      normalizedTopic = 'Scrum Artifacts';
    } else {
      normalizedTopic = 'Scrum Theory';
    }

    return Question(
      id: docId ?? map['id']?.toString() ?? '',
      question: qText.toString().trim(),
      options: parsedOptions,
      correctAnswers: parsedCorrect,
      explanation: expl.toString().trim(),
      topic: normalizedTopic,
      difficulty: map['difficulty']?.toString() ?? 'medium',
    );
  }

  bool isAnswerCorrect(List<int> userSelected) {
    if (userSelected.length != correctAnswers.length) return false;
    final sortedUser = List<int>.from(userSelected)..sort();
    final sortedCorrect = List<int>.from(correctAnswers)..sort();
    for (int i = 0; i < sortedCorrect.length; i++) {
      if (sortedUser[i] != sortedCorrect[i]) return false;
    }
    return true;
  }
}
