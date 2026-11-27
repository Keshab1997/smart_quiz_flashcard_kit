import 'package:flutter/material.dart';

import 'flashcard_sm2.dart';
import 'quiz_engine.dart';
import 'quiz_strings.dart';

class McqQuestionCard extends StatelessWidget {
  final QuizSessionController controller;
  final QuizStrings strings;
  final ValueChanged<QuizResultSummary>? onQuizFinished;

  const McqQuestionCard({
    super.key,
    required this.controller,
    this.strings = const QuizStrings(),
    this.onQuizFinished,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final q = controller.currentQuestion;
        final picked = controller.selectedOptionFor(q.id);
        final reveal =
            controller.config.revealAnswerImmediately && picked != null;

        return Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${controller.currentIndex + 1} / ${controller.questions.length}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  q.prompt,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < q.options.length; i++) ...[
                  _OptionTile(
                    label: q.options[i],
                    isSelected: picked == i,
                    isCorrect: i == q.correctIndex,
                    reveal: reveal,
                    onTap: () => controller.selectOption(i),
                  ),
                  const SizedBox(height: 8),
                ],
                if (reveal &&
                    q.explanation != null &&
                    q.explanation!.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${strings.explanationLabel}: ${q.explanation}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: controller.isLastQuestion
                      ? () {
                          final summary = controller.finishQuiz();
                          onQuizFinished?.call(summary);
                        }
                      : controller.nextQuestion,
                  child: Text(
                    controller.isLastQuestion
                        ? strings.submitExamLabel
                        : strings.nextLabel,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isCorrect;
  final bool reveal;
  final VoidCallback onTap;

  const _OptionTile({
    required this.label,
    required this.isSelected,
    required this.isCorrect,
    required this.reveal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Color border = scheme.outlineVariant;
    Color? bg;
    if (reveal && isCorrect) {
      border = Colors.green.shade700;
      bg = Colors.green.withValues(alpha: 0.14);
    } else if (reveal && isSelected && !isCorrect) {
      border = scheme.error;
      bg = scheme.errorContainer.withValues(alpha: 0.45);
    } else if (isSelected) {
      border = scheme.primary;
      bg = scheme.primaryContainer.withValues(alpha: 0.45);
    }

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 1.4),
        ),
        child: Text(label),
      ),
    );
  }
}

class QuizScoreSummaryCard extends StatelessWidget {
  final QuizResultSummary summary;
  final QuizStrings strings;
  final bool hasNegativeMarking;
  final VoidCallback? onShareScore;

  const QuizScoreSummaryCard({
    super.key,
    required this.summary,
    this.strings = const QuizStrings(),
    this.hasNegativeMarking = false,
    this.onShareScore,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.scoreCardTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              '${summary.rawScore} / ${summary.maxScore}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                Chip(
                    label: Text('${strings.correctLabel}: ${summary.correct}')),
                Chip(label: Text('${strings.wrongLabel}: ${summary.wrong}')),
                Chip(
                    label: Text('${strings.skippedLabel}: ${summary.skipped}')),
              ],
            ),
            if (hasNegativeMarking) ...[
              const SizedBox(height: 8),
              Text(
                strings.negativeMarkNote,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
            if (onShareScore != null) ...[
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                icon: const Icon(Icons.share_outlined, size: 18),
                label: Text(strings.shareScoreLabel),
                onPressed: onShareScore,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class FlashcardFlipCard extends StatefulWidget {
  final FlashcardItem item;
  final QuizStrings strings;
  final ValueChanged<int>? onQualityRated;

  const FlashcardFlipCard({
    super.key,
    required this.item,
    this.strings = const QuizStrings(),
    this.onQualityRated,
  });

  @override
  State<FlashcardFlipCard> createState() => _FlashcardFlipCardState();
}

class _FlashcardFlipCardState extends State<FlashcardFlipCard> {
  bool _revealed = false;

  @override
  void didUpdateWidget(covariant FlashcardFlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id) {
      _revealed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _revealed = !_revealed),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _revealed ? widget.item.back : widget.item.front,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              if (_revealed && widget.item.example != null) ...[
                const SizedBox(height: 8),
                Text(
                  widget.item.example!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 12),
              if (!_revealed)
                Text(
                  s.tapToFlipHint,
                  style: Theme.of(context).textTheme.labelSmall,
                )
              else if (widget.onQualityRated != null)
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () => widget.onQualityRated!(2),
                      child: Text(s.rateHardLabel),
                    ),
                    FilledButton.tonal(
                      onPressed: () => widget.onQualityRated!(4),
                      child: Text(s.rateGoodLabel),
                    ),
                    FilledButton(
                      onPressed: () => widget.onQualityRated!(5),
                      child: Text(s.rateEasyLabel),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
