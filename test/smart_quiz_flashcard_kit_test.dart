import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_quiz_flashcard_kit/smart_quiz_flashcard_kit.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('MCQ engine applies negative marking and tracks MistakeBank', () async {
    final bank = await MistakeBank.create();
    final controller = QuizSessionController(
      config: const QuizConfig(
        marksPerCorrect: 1.0,
        negativeMarkPerWrong: 0.25,
      ),
      mistakeBank: bank,
      questions: const [
        QuizQuestion(
          id: 'q1',
          prompt: 'Capital of West Bengal?',
          options: ['Kolkata', 'Siliguri'],
          correctIndex: 0,
        ),
        QuizQuestion(
          id: 'q2',
          prompt: '2 + 2 = ?',
          options: ['3', '4'],
          correctIndex: 1,
        ),
      ],
    );

    await controller.selectOption(0); // q1 correct (+1.0)
    controller.nextQuestion();
    await controller.selectOption(0); // q2 wrong (-0.25)

    final result = controller.finishQuiz();
    expect(result.correct, 1);
    expect(result.wrong, 1);
    expect(result.rawScore, 0.75);
    expect(bank.mistakeIds, ['q2']);
  });

  test('SM-2 flashcard controller schedules growing review intervals',
      () async {
    final now = DateTime.utc(2026, 11, 28);
    final deck = await FlashcardDeckController.create(now: () => now);
    final p1 = await deck.recordReview(cardId: 'w1', quality: 5);
    expect(p1.intervalDays, 1);
    final p2 = await deck.recordReview(cardId: 'w1', quality: 5);
    expect(p2.intervalDays, 6);
  });

  testWidgets('Bangla McqQuestionCard and FlashcardFlipCard work cleanly',
      (tester) async {
    final quiz = QuizSessionController(
      questions: const [
        QuizQuestion(
          id: 'bn1',
          prompt: 'পশ্চিমবঙ্গের রাজধানী কোনটি?',
          options: ['কলকাতা', 'দার্জিলিং'],
          correctIndex: 0,
          explanation: 'কলকাতা পশ্চিমবঙ্গের রাজধানী।',
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                McqQuestionCard(
                  controller: quiz,
                  strings: const QuizStrings.bn(),
                ),
                const FlashcardFlipCard(
                  item: FlashcardItem(
                    id: 'f1',
                    front: 'Resilient',
                    back: 'ঘুরে দাঁড়াতে সক্ষম',
                  ),
                  strings: QuizStrings.bn(),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('কলকাতা'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ব্যাখ্যা:'), findsOneWidget);

    await tester.tap(find.text('Resilient'));
    await tester.pumpAndSettle();
    expect(find.text('ঘুরে দাঁড়াতে সক্ষম'), findsOneWidget);
  });
}
