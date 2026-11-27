import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class FlashcardItem {
  final String id;
  final String front;
  final String back;
  final String? example;

  const FlashcardItem({
    required this.id,
    required this.front,
    required this.back,
    this.example,
  });
}

class Sm2Progress {
  final int repetitions;
  final int intervalDays;
  final double easinessFactor;
  final DateTime nextReviewAt;

  const Sm2Progress({
    this.repetitions = 0,
    this.intervalDays = 0,
    this.easinessFactor = 2.5,
    required this.nextReviewAt,
  });

  Sm2Progress review({required int quality, required DateTime now}) {
    final clampedQ = quality.clamp(0, 5);
    int nextReps;
    int nextInterval;
    if (clampedQ < 3) {
      nextReps = 0;
      nextInterval = 1;
    } else {
      nextReps = repetitions + 1;
      if (nextReps == 1) {
        nextInterval = 1;
      } else if (nextReps == 2) {
        nextInterval = 6;
      } else {
        nextInterval = (intervalDays * easinessFactor).round().clamp(1, 3650);
      }
    }
    final delta = 0.1 - (5 - clampedQ) * (0.08 + (5 - clampedQ) * 0.02);
    final nextEf = (easinessFactor + delta).clamp(1.3, 3.2);
    return Sm2Progress(
      repetitions: nextReps,
      intervalDays: nextInterval,
      easinessFactor: nextEf,
      nextReviewAt: now.toUtc().add(Duration(days: nextInterval)),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'r': repetitions,
        'i': intervalDays,
        'ef': easinessFactor,
        'due': nextReviewAt.toUtc().toIso8601String(),
      };

  factory Sm2Progress.fromJson(Map<String, dynamic> json) => Sm2Progress(
        repetitions: json['r'] as int? ?? 0,
        intervalDays: json['i'] as int? ?? 0,
        easinessFactor: (json['ef'] as num?)?.toDouble() ?? 2.5,
        nextReviewAt: DateTime.tryParse(json['due'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      );
}

class FlashcardDeckController {
  static const String _kDeckPrefsKey = 'quiz_kit.sm2_progress_v1';

  final SharedPreferences _prefs;
  final DateTime Function() _now;
  final Map<String, Sm2Progress> _progress = <String, Sm2Progress>{};

  FlashcardDeckController._(this._prefs, this._now) {
    final raw = _prefs.getString(_kDeckPrefsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          if (entry.value is Map<String, dynamic>) {
            _progress[entry.key] =
                Sm2Progress.fromJson(entry.value as Map<String, dynamic>);
          }
        }
      } catch (_) {}
    }
  }

  static Future<FlashcardDeckController> create({
    SharedPreferences? prefs,
    DateTime Function()? now,
  }) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    return FlashcardDeckController._(p, now ?? DateTime.now);
  }

  Sm2Progress? progressFor(String cardId) => _progress[cardId];

  List<FlashcardItem> dueCards(List<FlashcardItem> allCards) {
    final nowUtc = _now().toUtc();
    return allCards.where((c) {
      final p = _progress[c.id];
      return p == null || !p.nextReviewAt.isAfter(nowUtc);
    }).toList(growable: false);
  }

  Future<Sm2Progress> recordReview({
    required String cardId,
    required int quality,
  }) async {
    final nowUtc = _now().toUtc();
    final current = _progress[cardId] ?? Sm2Progress(nextReviewAt: nowUtc);
    final updated = current.review(quality: quality, now: nowUtc);
    _progress[cardId] = updated;
    await _prefs.setString(
      _kDeckPrefsKey,
      jsonEncode(
        _progress.map((k, v) => MapEntry(k, v.toJson())),
      ),
    );
    return updated;
  }
}
