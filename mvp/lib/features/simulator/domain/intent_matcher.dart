import '../../learn/domain/recall_grading.dart';
import 'clinical_case.dart';

enum MatchKind { matched, ambiguous, unrecognized }

class IntentMatch {
  const IntentMatch._(this.kind, [this.intent]);

  /// A guided question, chosen directly.
  const IntentMatch.forIntent(HistoryIntent this.intent)
    : kind = MatchKind.matched;

  final MatchKind kind;
  final HistoryIntent? intent;
}

/// Maps a typed or spoken history question to one of the case's intents,
/// deterministically and offline (CLINICAL_SIMULATOR.md, Interpretation).
///
/// An intent matches when every one of its keyword groups has a word in the
/// question. The intent with the most groups wins, so "pain at night" beats
/// "pain". If two intents tie, the question is ambiguous. Nothing outside the
/// case's intents is ever answered.
abstract final class IntentMatcher {
  static IntentMatch match(List<HistoryIntent> intents, String question) {
    final text = RecallGrader.normalize(question);
    if (text.isEmpty) return const IntentMatch._(MatchKind.unrecognized);
    final tokens = text.split(' ');

    var best = 0;
    final winners = <HistoryIntent>[];
    for (final intent in intents) {
      if (intent.keywords.isEmpty) continue;
      if (!intent.keywords.every((g) => g.any((k) => _has(text, tokens, k)))) {
        continue;
      }
      final n = intent.keywords.length;
      if (n > best) {
        best = n;
        winners
          ..clear()
          ..add(intent);
      } else if (n == best) {
        winners.add(intent);
      }
    }
    return switch (winners.length) {
      0 => const IntentMatch._(MatchKind.unrecognized),
      1 => IntentMatch._(MatchKind.matched, winners.single),
      _ => const IntentMatch._(MatchKind.ambiguous),
    };
  }

  /// Whether every keyword group has a word in [text] (normalized).
  static bool mentionsAll(String text, List<List<String>> groups) {
    final t = RecallGrader.normalize(text);
    final tokens = t.split(' ');
    return groups.every((g) => g.any((k) => _has(t, tokens, k)));
  }

  static bool mentionsAny(String text, List<String> keywords) {
    final t = RecallGrader.normalize(text);
    final tokens = t.split(' ');
    return keywords.any((k) => _has(t, tokens, k));
  }

  static bool _has(String text, List<String> tokens, String keyword) {
    final prefix = keyword.endsWith('*');
    final k = RecallGrader.normalize(
      prefix ? keyword.substring(0, keyword.length - 1) : keyword,
    );
    if (k.isEmpty) return false;
    if (k.contains(' ')) return ' $text '.contains(' $k ');
    final tolerance = RecallGrader.typoTolerance(k);
    for (final t in tokens) {
      if (prefix ? t.startsWith(k) : t == k) return true;
      if (tolerance > 0 &&
          RecallGrader.editDistance(
                prefix && t.length > k.length ? t.substring(0, k.length) : t,
                k,
                limit: tolerance,
              ) <=
              tolerance) {
        return true;
      }
    }
    return false;
  }
}
