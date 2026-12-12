import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/question.dart';
import 'sample_questions.dart';

class OfflineDataService {
  static final OfflineDataService _instance = OfflineDataService._internal();
  factory OfflineDataService() => _instance;
  OfflineDataService._internal();

  List<Question>? _cachedQuestions;
  List<Question>? get cachedQuestions => _cachedQuestions;

  /// Load all 1000+ questions from local bundled offline dataset
  Future<List<Question>> loadQuestions() async {
    if (_cachedQuestions != null && _cachedQuestions!.isNotEmpty) {
      return _cachedQuestions!;
    }

    try {
      final jsonString = await rootBundle.loadString('assets/data/questions.json');
      final List<dynamic> jsonList = json.decode(jsonString);

      final questions = jsonList.map((item) {
        return Question.fromMap(Map<String, dynamic>.from(item));
      }).where((q) => q.question.isNotEmpty && q.options.isNotEmpty).toList();

      if (questions.isNotEmpty) {
        _cachedQuestions = questions;
        debugPrint('OfflineDataService: Successfully loaded ${questions.length} offline questions from assets/data/questions.json.');
        return questions;
      }
    } catch (e) {
      debugPrint('OfflineDataService: Asset loading error ($e). Falling back to SampleQuestions.');
    }

    _cachedQuestions = List<Question>.from(SampleQuestions.list);
    return _cachedQuestions!;
  }
}

