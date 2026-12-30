// File: lib/services/match_engine.dart
// Purpose: Pure Dart Smart Auto-Match algorithm (no internet or external AI API).
// Sections: [MATCH] Score Calculator | [MATCH] Best Opposite Match

import '../models/app_models.dart';

// Result object containing the matched opposite item and percentage score
class MatchResult {
  final CampusItem? matchedItem;
  final int scorePercent;
  final String reason;

  const MatchResult({
    this.matchedItem,
    required this.scorePercent,
    required this.reason,
  });
}

// ===== [MATCH] AUTO-MATCH SCORE =====
class MatchEngine {
  // Compute similarity score (0..100) using Category + Zone + Keywords
  static int calculateScore(CampusItem a, CampusItem b) {
    if (a.type == b.type) return 0;
    int score = 0;

    // 1. Category match (40 points)
    if (a.category.toLowerCase() == b.category.toLowerCase()) {
      score += 40;
    }

    // 2. Campus zone match (30 points)
    if (a.zone.toLowerCase() == b.zone.toLowerCase()) {
      score += 30;
    }

    // 3. Keyword overlap from title and description (up to 30 points)
    final wordsA = _extractKeywords('${a.title} ${a.description}');
    final wordsB = _extractKeywords('${b.title} ${b.description}');
    if (wordsA.isNotEmpty && wordsB.isNotEmpty) {
      final shared = wordsA.intersection(wordsB).length;
      final minLen = wordsA.length < wordsB.length ? wordsA.length : wordsB.length;
      score += ((shared / minLen) * 30).round().clamp(0, 30);
    }

    return score.clamp(0, 99);
  }

  // ===== [MATCH] BEST OPPOSITE MATCH =====
  // Find the strongest opposite (Lost <-> Found) item from the local list
  static MatchResult findBestMatch(CampusItem target, List<CampusItem> all) {
    CampusItem? best;
    int bestScore = 0;

    for (final candidate in all) {
      if (candidate.id == target.id || candidate.type == target.type) continue;
      final sc = calculateScore(target, candidate);
      if (sc > bestScore) {
        bestScore = sc;
        best = candidate;
      }
    }

    if (best == null || bestScore < 40) {
      return const MatchResult(
        matchedItem: null,
        scorePercent: 0,
        reason: 'No strong match yet',
      );
    }

    final reasons = <String>[];
    if (best.category == target.category) reasons.add('Same Category');
    if (best.zone == target.zone) reasons.add('Same Zone');
    if (bestScore >= 75) reasons.add('Keyword Match');

    return MatchResult(
      matchedItem: best,
      scorePercent: bestScore,
      reason: reasons.isEmpty ? 'Partial Match' : reasons.join(' + '),
    );
  }

  // Keep meaningful lowercase keywords longer than 2 characters
  static Set<String> _extractKeywords(String text) {
    const stopWords = {'the', 'and', 'for', 'with', 'near', 'from', 'lost', 'found'};
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2 && !stopWords.contains(w))
        .toSet();
  }
}