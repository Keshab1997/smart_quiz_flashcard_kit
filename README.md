# smart_quiz_flashcard_kit

Timed MCQ exam engine with negative marking + SM-2 spaced-repetition flashcards for Flutter learning apps (EN + বাংলা):

- **`QuizSessionController`** — full MCQ session: select/skip/next, instant or deferred answer reveal, score with **negative marking** (`marksPerCorrect`, `negativeMarkPerWrong`)
- **`MistakeBank`** — wrong answers auto-persist (`shared_preferences`) so you can build a "practice your mistakes" mode in one line
- **SM-2 flashcards** — the proven SuperMemo-2 algorithm (`Sm2Progress.review(quality: 0–5)`) with easiness-factor clamping, plus `FlashcardDeckController` that persists progress and hands you today's `dueCards()`
- **Material 3 widgets** — `McqQuestionCard` (answer states, reveal colors), `QuizScoreSummaryCard`, and a flip-animated `FlashcardFlipCard`
- **EN / বাংলা strings** — `QuizStrings.bn()` localizes the whole UI

## Install

```yaml
dependencies:
  smart_quiz_flashcard_kit:
    git:
      url: https://github.com/Keshab1997/smart_quiz_flashcard_kit.git
      ref: main
```

## Quick Start — MCQ exam

```dart
import 'package:smart_quiz_flashcard_kit/smart_quiz_flashcard_kit.dart';

final mistakes = await MistakeBank.create();

final quiz = QuizSessionController(
  questions: [
    const QuizQuestion(
      id: 'q1',
      prompt: 'ঢাকা কোন নদীর তীরে অবস্থিত?',
      options: ['পদ্মা', 'মেঘনা', 'বুড়িগঙ্গা', 'যমুনা'],
      correctIndex: 2,
      explanation: 'ঢাকা বুড়িগঙ্গা নদীর তীরে অবস্থিত।',
    ),
  ],
  config: const QuizConfig(
    marksPerCorrect: 1,
    negativeMarkPerWrong: 0.25,   // SSC/competitive-exam style
    revealAnswerImmediately: true,
  ),
  mistakeBank: mistakes,          // wrong answers saved automatically
);

McqQuestionCard(controller: quiz, strings: const QuizStrings.bn());

final summary = quiz.finishQuiz();
QuizScoreSummaryCard(summary: summary);   // correct/wrong/skipped/score
```

## Quick Start — SM-2 flashcards

```dart
final deck = await FlashcardDeckController.create();

final due = deck.dueCards(allCards);      // only cards due today
FlashcardFlipCard(item: due.first);       // tap-to-flip card

// After the user rates recall (0 = blackout … 5 = perfect):
await deck.recordReview(cardId: due.first.id, quality: 4);
// next review interval & easiness factor update automatically
```

## API

| Symbol | What it does |
|---|---|
| `QuizQuestion` / `QuizConfig` / `QuizResultSummary` | exam data model (id, options, correctIndex, explanation, topic) |
| `QuizSessionController` | `selectOption`, `nextQuestion`, `finishQuiz`, `computeSummary` |
| `MistakeBank.create()` | `recordOutcome`, `contains`, `clear` — persisted wrong-answer ids |
| `Sm2Progress.review(quality:, now:)` | pure SM-2 step (testable, no I/O) |
| `FlashcardDeckController.create()` | `dueCards`, `recordReview`, `progressFor` — persisted deck state |
| `McqQuestionCard` / `QuizScoreSummaryCard` / `FlashcardFlipCard` | drop-in Material 3 UI |
| `QuizStrings` / `QuizStrings.bn()` | all labels, English / বাংলা |
