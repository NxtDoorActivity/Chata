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

class ExamMatch {
  const ExamMatch(this.kind, [this.item]);

  final MatchKind kind;
  final ExamItem? item;
}

/// Maps an assessment named from memory (advanced difficulty) to one of the
/// case's assessments, by its label or an alias.
///
/// The whole request is compared with each name, ignoring filler words
/// ("palpate", "test", "check") and spacing, with the recall grader's typo
/// tolerance. The closest name wins; a tie is ambiguous. Assessments the
/// case does not list are never invented.
abstract final class ExamMatcher {
  static const ignore = {
    'a',
    'an',
    'the',
    'of',
    'for',
    'to',
    'on',
    'i',
    'will',
    'lets',
    'let',
    'please',
    'do',
    'perform',
    'performing',
    'check',
    'checking',
    'assess',
    'assessing',
    'assessment',
    'test',
    'tests',
    'testing',
    'sign',
    'palpate',
    'palpating',
    'palpation',
    'observe',
    'look',
    'at',
    'measure',
    'right',
    'left',
    'shoulder',
    'his',
    'her',
    'their',
    'patient',
    's',
  };

  static String _key(String s) => [
    for (final t in RecallGrader.normalize(s).split(' '))
      if (t.isNotEmpty && !ignore.contains(t)) t,
  ].join();

  static ExamMatch match(List<ExamItem> items, String request) {
    final q = _key(request);
    if (q.isEmpty) return const ExamMatch(MatchKind.unrecognized);
    int? best;
    final winners = <ExamItem>{};
    for (final x in items) {
      for (final form in [x.label, ...x.aliases]) {
        final k = _key(form);
        if (k.isEmpty) continue;
        final longer = k.length > q.length ? k : q;
        final tolerance = RecallGrader.typoTolerance(longer);
        final d = RecallGrader.editDistance(q, k, limit: tolerance);
        if (d > tolerance) continue;
        if (best == null || d < best) {
          best = d;
          winners
            ..clear()
            ..add(x);
        } else if (d == best) {
          winners.add(x);
        }
      }
    }
    return switch (winners.length) {
      0 => const ExamMatch(MatchKind.unrecognized),
      1 => ExamMatch(MatchKind.matched, winners.single),
      _ => const ExamMatch(MatchKind.ambiguous),
    };
  }
}
