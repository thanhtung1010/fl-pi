import 'pi_command_constants.dart';

/// Computes a case-insensitive fuzzy match score for [query] against [text],
/// mirroring `@ng-pi/command` `fuzzyScore`.
int piFuzzyScore(String text, String query) {
  final String q = query.trim().toLowerCase();
  if (q.isEmpty) {
    return 1;
  }
  final String t = text.toLowerCase();
  if (t == q) {
    return PiCommandConstants.exactMatchScore;
  }
  if (t.startsWith(q)) {
    return PiCommandConstants.prefixMatchScore;
  }
  final int subIndex = t.indexOf(q);
  if (subIndex >= 0) {
    final int score = PiCommandConstants.substringBaseScore - subIndex;
    return score > 1 ? score : 1;
  }

  int qi = 0;
  int score = 0;
  int consecutive = 0;
  for (int ti = 0; ti < t.length && qi < q.length; ti++) {
    if (t.codeUnitAt(ti) == q.codeUnitAt(qi)) {
      qi++;
      consecutive++;
      score +=
          PiCommandConstants.subsequenceBaseScore +
          consecutive * PiCommandConstants.subsequenceStreakBonus;
    } else {
      consecutive = 0;
    }
  }
  return qi == q.length ? score : 0;
}

/// Computes the best fuzzy match score across a command item's searchable fields.
int piScoreCommandItem(PiCommandItem item, String query) {
  if (query.trim().isEmpty) {
    return 1;
  }
  int best = piFuzzyScore(item.label, query);
  if (item.description != null) {
    final int s = piFuzzyScore(item.description!, query);
    if (s > best) {
      best = s;
    }
  }
  if (item.group != null) {
    final int s = piFuzzyScore(item.group!, query);
    if (s > best) {
      best = s;
    }
  }
  for (final String kw in item.keywords) {
    final int s = piFuzzyScore(kw, query);
    if (s > best) {
      best = s;
    }
  }
  return best;
}

/// Filters and ranks [items] by [query], preserving original order when empty.
List<PiCommandItem> piFilterCommandItems(
  List<PiCommandItem> items,
  String query,
) {
  if (query.trim().isEmpty) {
    return List<PiCommandItem>.unmodifiable(items);
  }
  final List<({PiCommandItem item, int score})> scored =
      <({PiCommandItem item, int score})>[];
  for (final PiCommandItem item in items) {
    final int s = piScoreCommandItem(item, query);
    if (s > 0) {
      scored.add((item: item, score: s));
    }
  }
  scored.sort(
    (
      ({PiCommandItem item, int score}) a,
      ({PiCommandItem item, int score}) b,
    ) => b.score.compareTo(a.score),
  );
  return scored
      .map((({PiCommandItem item, int score}) e) => e.item)
      .toList(growable: false);
}
