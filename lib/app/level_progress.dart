import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The best result a player has earned on one level.
///
/// Stars and score are tracked independently, so replaying a level never
/// lowers a record: the map always shows the best star rating and the best
/// score reached across every completed attempt.
@immutable
class LevelRecord {
  const LevelRecord({
    required this.stars,
    required this.bestScore,
    required this.cleared,
  });

  /// Best star rating earned (0..[LevelProgress.maxStars]).
  final int stars;

  /// Best mastery score earned (0..1000).
  final int bestScore;

  /// True once the case has been closed at least once.
  final bool cleared;

  static const LevelRecord empty =
      LevelRecord(stars: 0, bestScore: 0, cleared: false);

  /// Folds a fresh run into this record, keeping the best of each stat.
  LevelRecord merge({
    required bool won,
    required int stars,
    required int score,
  }) {
    return LevelRecord(
      stars: stars > this.stars ? stars : this.stars,
      bestScore: score > bestScore ? score : bestScore,
      cleared: cleared || won,
    );
  }

  Map<String, dynamic> toJson() => {
        's': stars,
        'p': bestScore,
        'c': cleared,
      };

  static LevelRecord fromJson(Map<String, dynamic> json) {
    return LevelRecord(
      stars: (json['s'] as num?)?.toInt() ?? 0,
      bestScore: (json['p'] as num?)?.toInt() ?? 0,
      cleared: json['c'] == true,
    );
  }
}

/// Tiny, persistent store for per-level best results.
///
/// Backed by `shared_preferences` (localStorage on the web), so the stars and
/// scores survive closing the app. Reads are exposed through [records] so the
/// level select can rebuild the moment a run is saved.
class LevelProgress {
  LevelProgress._();

  static final LevelProgress instance = LevelProgress._();

  static const int maxStars = 3;
  static const String _storageKey = 'level_progress_v1';

  final ValueNotifier<Map<int, LevelRecord>> records =
      ValueNotifier<Map<int, LevelRecord>>(const <int, LevelRecord>{});

  /// The saved record for [level], or null if it was never cleared.
  LevelRecord? recordFor(int level) => records.value[level];

  /// Loads saved records. Safe to call more than once; corrupt storage is
  /// treated as "no records yet" instead of crashing the app.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final parsed = <int, LevelRecord>{};
      decoded.forEach((key, value) {
        final level = int.tryParse('$key');
        if (level == null || value is! Map) return;
        parsed[level] = LevelRecord.fromJson(value.cast<String, dynamic>());
      });
      records.value = parsed;
    } catch (_) {
      // Unavailable or corrupt storage: start from a clean slate.
    }
  }

  /// Saves the result of a finished run. Only completed (won) cases are
  /// recorded; losing does not create a star entry on the map.
  Future<void> submit({
    required int level,
    required bool won,
    required int stars,
    required int score,
  }) async {
    if (!won) return;

    final current = records.value[level] ?? LevelRecord.empty;
    final next = current.merge(won: won, stars: stars, score: score);

    // Update listeners immediately so the level select reflects the new best
    // before the async disk write finishes.
    records.value = <int, LevelRecord>{...records.value, level: next};

    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(<String, dynamic>{
        for (final entry in records.value.entries)
          '${entry.key}': entry.value.toJson(),
      });
      await prefs.setString(_storageKey, encoded);
    } catch (_) {
      // Keep the in-memory record even if persistence fails.
    }
  }
}
