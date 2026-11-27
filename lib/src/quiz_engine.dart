import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuizQuestion {
  final String id;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String? explanation;
  final String? topic;

  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.explanation,
    this.topic,
  });
}

class QuizConfig {
  final double marksPerCorrect;
  final double negativeMarkPerWrong;
  final bool revealAnswerImmediately;

  const QuizConfig({
    this.marksPerCorrect = 1.0,
    this.negativeMarkPerWrong = 0.0,
    this.revealAnswerImmediately = true,
  });
}

class QuizResultSummary {
  final int totalQuestions;
  final int correct;
  final int wrong;
  final int skipped;
  final double rawScore;
  final double maxScore;

  const QuizResultSummary({
    required this.totalQuestions,
    required this.correct,
    required this.wrong,
    required this.skipped,
    required this.rawScore,
    required this.maxScore,
  });

  int get attempted => correct + wrong;

  double get accuracyPercent =>
      attempted == 0 ? 0.0 : (correct / attempted) * 100.0;
}

class MistakeBank {
  static const String _kMistakeIdsKey = 'quiz_kit.mistake_ids_v1';
  final SharedPreferences _prefs;
  final List<String> _ids = <String>[];

  MistakeBank._(this._prefs) {
    _ids.addAll(_prefs.getStringList(_kMistakeIdsKey) ?? const <String>[]);
  }

  static Future<MistakeBank> create({SharedPreferences? prefs}) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    return MistakeBank._(p);
  }

  List<String> get mistakeIds => List.unmodifiable(_ids);

  bool contains(String questionId) => _ids.contains(questionId);

  Future<void> recordOutcome({
    required String questionId,
    required bool isCorrect,
  }) async {
    if (isCorrect) {
      _ids.remove(questionId);
    } else if (!_ids.contains(questionId)) {
      _ids.insert(0, questionId);
    }
    await _prefs.setStringList(_kMistakeIdsKey, _ids);
  }

  Future<void> clear() async {
    _ids.clear();
    await _prefs.remove(_kMistakeIdsKey);
  }
}

class QuizSessionController extends ChangeNotifier {
  final List<QuizQuestion> questions;
  final QuizConfig config;
  final MistakeBank? mistakeBank;

  int _currentIndex = 0;
  bool _isFinished = false;
  final Map<String, int> _selectedAnswers = <String, int>{};

  QuizSessionController({
    required this.questions,
    this.config = const QuizConfig(),
    this.mistakeBank,
  }) : assert(questions.isNotEmpty, 'questions must not be empty');

  int get currentIndex => _currentIndex;
  bool get isFinished => _isFinished;
  QuizQuestion get currentQuestion => questions[_currentIndex];
  bool get isLastQuestion => _currentIndex >= questions.length - 1;
  int? selectedOptionFor(String questionId) => _selectedAnswers[questionId];

  Future<void> selectOption(int optionIndex) async {
    if (_isFinished) return;
    final q = currentQuestion;
    if (config.revealAnswerImmediately && _selectedAnswers.containsKey(q.id)) {
      return;
    }
    _selectedAnswers[q.id] = optionIndex;
    if (mistakeBank != null) {
      await mistakeBank!.recordOutcome(
        questionId: q.id,
        isCorrect: optionIndex == q.correctIndex,
      );
    }
    notifyListeners();
  }

  void nextQuestion() {
    if (_currentIndex < questions.length - 1) {
      _currentIndex += 1;
      notifyListeners();
    }
  }

  QuizResultSummary finishQuiz() {
    _isFinished = true;
    final summary = computeSummary();
    notifyListeners();
    return summary;
  }

  QuizResultSummary computeSummary() {
    var correct = 0;
    var wrong = 0;
    var skipped = 0;
    for (final q in questions) {
      final picked = _selectedAnswers[q.id];
      if (picked == null) {
        skipped += 1;
      } else if (picked == q.correctIndex) {
        correct += 1;
      } else {
        wrong += 1;
      }
    }
    final raw = (correct * config.marksPerCorrect) -
        (wrong * config.negativeMarkPerWrong);
    final roundedScore = (raw * 100.0).roundToDouble() / 100.0;
    return QuizResultSummary(
      totalQuestions: questions.length,
      correct: correct,
      wrong: wrong,
      skipped: skipped,
      rawScore: roundedScore,
      maxScore: questions.length * config.marksPerCorrect,
    );
  }
}
