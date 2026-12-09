import 'dart:math' as math;

/// One part of an expected answer, e.g. "supraspinatus" in "name the four
/// rotator cuff muscles".
class AnswerComponent {
  const AnswerComponent({
    required this.id,
    required this.display,
    required this.accepted,
    this.weight = 1,
  });

  factory AnswerComponent.fromJson(Map<String, dynamic> j) => AnswerComponent(
    id: j['id'] as String,
    display: j['display'] as String,
    accepted: [for (final a in j['accepted'] as List) a as String],
    weight: (j['weight'] as num?)?.toDouble() ?? 1,
  );

  final String id;

  /// Preferred term with correct spelling, shown in feedback.
  final String display;

  /// Accepted forms: the term, synonyms and abbreviations.
  final List<String> accepted;
  final double weight;
}

/// A known wrong answer with its explanation, e.g. "teres major" for a
/// rotator cuff question.
class Distractor {
  const Distractor({required this.forms, required this.feedback});

  factory Distractor.fromJson(Map<String, dynamic> j) => Distractor(
    forms: [for (final f in j['forms'] as List) f as String],
    feedback: j['feedback'] as String,
  );

  final List<String> forms;
  final String feedback;
}

/// Validated answer rubric (spec §17). Grading is deterministic: no AI
/// judges medical correctness.
class AnswerRubric {
  const AnswerRubric({
    required this.id,
    required this.components,
    this.distractors = const [],
    this.ignoreWords = const [],
    this.partialCredit = false,
  });

  factory AnswerRubric.fromJson(Map<String, dynamic> j) => AnswerRubric(
    id: j['id'] as String,
    components: [
      for (final c in j['components'] as List)
        AnswerComponent.fromJson((c as Map).cast<String, dynamic>()),
    ],
    distractors: [
      for (final d in j['distractors'] as List? ?? const [])
        Distractor.fromJson((d as Map).cast<String, dynamic>()),
    ],
    ignoreWords: [
      for (final w in j['ignoreWords'] as List? ?? const []) w as String,
    ],
    partialCredit: j['partialCredit'] as bool? ?? false,
  );

  final String id;
  final List<AnswerComponent> components;
  final List<Distractor> distractors;

  /// Words dropped before matching, e.g. "the", "muscle", "nerve".
  final List<String> ignoreWords;

  /// Whether a multi-part answer earns credit per part.
  final bool partialCredit;
}

enum AnswerOutcome { correct, partial, incorrect }

class ComponentResult {
  const ComponentResult({
    required this.component,
    required this.matchedText,
    required this.spellingCorrected,
    required this.hedged,
  });

  final AnswerComponent component;

  /// What the learner wrote for this part, or null if missing.
  final String? matchedText;

  /// Accepted despite a small spelling difference.
  final bool spellingCorrected;

  /// The learner also gave a known wrong answer, so this part earns no
  /// credit (prevents listing every candidate).
  final bool hedged;

  bool get credited => matchedText != null && !hedged;
}

class RecallGrade {
  const RecallGrade({
    required this.score,
    required this.outcome,
    required this.components,
    required this.distractorsHit,
  });

  /// 0–1, weighted by component.
  final double score;
  final AnswerOutcome outcome;
  final List<ComponentResult> components;
  final List<Distractor> distractorsHit;
}

/// Grades free-text answers (typed, or transcribed speech) against a rubric.
///
/// Answers are normalized (case, accents, punctuation, ignore-words), split
/// into tokens, and every run of tokens is compared with every accepted form
/// and distractor. The closest match claims those tokens, so an exact known
/// wrong answer ("teres major") always beats a fuzzy right one
/// ("teres minor"). Small typos are tolerated in proportion to term length;
/// short terms and abbreviations must match exactly. Spacing is ignored, so
/// a term split or joined by speech recognition still matches.
abstract final class RecallGrader {
  static RecallGrade grade(AnswerRubric rubric, String answer) {
    final ignore = {for (final w in rubric.ignoreWords) normalize(w)};
    final tokens = _tokens(answer, ignore);

    final targets = <_Target>[
      for (final (i, c) in rubric.components.indexed)
        for (final form in c.accepted)
          if (_tokens(form, ignore) case final t when t.isNotEmpty)
            _Target(t, componentIndex: i),
      for (final (i, d) in rubric.distractors.indexed)
        for (final form in d.forms)
          if (_tokens(form, ignore) case final t when t.isNotEmpty)
            _Target(t, distractorIndex: i),
    ];

    final candidates = <_Match>[];
    for (final target in targets) {
      final n = target.tokens.length;
      final expected = target.tokens.join(' ');
      final compact = target.tokens.join();
      final tolerance = typoTolerance(expected);
      // Windows one shorter to two longer than the term, compared without
      // spaces, so "supra spinatus" (common in speech transcripts) or
      // "teresminor" still match.
      for (var size = math.max(1, n - 1); size <= n + 2; size++) {
        for (var start = 0; start + size <= tokens.length; start++) {
          final words = tokens.sublist(start, start + size);
          var d = editDistance(words.join(), compact, limit: tolerance);
          if (size == n) {
            d = math.min(
              d,
              editDistance(words.join(' '), expected, limit: tolerance),
            );
          }
          if (d <= tolerance) candidates.add(_Match(start, size, target, d));
        }
      }
    }
    candidates.sort((a, b) {
      final byDistance = a.distance.compareTo(b.distance);
      if (byDistance != 0) return byDistance;
      final byLength = b.length.compareTo(a.length);
      if (byLength != 0) return byLength;
      // On equal terms a known wrong answer wins: never give the benefit of
      // the doubt to something that is also a listed mistake.
      return (a.target.distractorIndex == null ? 1 : 0).compareTo(
        b.target.distractorIndex == null ? 1 : 0,
      );
    });

    final used = List.filled(tokens.length, false);
    final matched = <int, _Match>{};
    final hit = <int>{};
    for (final m in candidates) {
      if (used.sublist(m.start, m.start + m.length).any((u) => u)) continue;
      final ci = m.target.componentIndex;
      if (ci != null && matched.containsKey(ci)) continue;
      used.fillRange(m.start, m.start + m.length, true);
      if (ci != null) {
        matched[ci] = m;
      } else {
        hit.add(m.target.distractorIndex!);
      }
    }

    // Single-part answer plus a known wrong one is a hedge: no credit. In a
    // list, each known wrong item cancels one part's worth of credit, so
    // listing every candidate does not pay.
    final single = rubric.components.length == 1;
    final results = <ComponentResult>[
      for (final (i, c) in rubric.components.indexed)
        ComponentResult(
          component: c,
          matchedText: matched[i] == null
              ? null
              : tokens
                    .sublist(
                      matched[i]!.start,
                      matched[i]!.start + matched[i]!.length,
                    )
                    .join(' '),
          spellingCorrected: (matched[i]?.distance ?? 0) > 0,
          hedged: single && matched[i] != null && hit.isNotEmpty,
        ),
    ];

    final total = rubric.components.fold<double>(0, (s, c) => s + c.weight);
    var earned = results
        .where((r) => r.credited)
        .fold<double>(0, (s, r) => s + r.component.weight);
    if (!single && rubric.components.isNotEmpty) {
      earned -= hit.length * total / rubric.components.length;
    }
    earned = math.max(0, earned);
    var score = total == 0 ? 0.0 : earned / total;
    if (!rubric.partialCredit && score < 1) score = 0;

    return RecallGrade(
      score: score,
      outcome: score >= 1
          ? AnswerOutcome.correct
          : score > 0
          ? AnswerOutcome.partial
          : AnswerOutcome.incorrect,
      components: results,
      distractorsHit: [
        for (final i in hit.toList()..sort()) rubric.distractors[i],
      ],
    );
  }

  /// Allowed spelling slips: none up to 4 characters, 1 up to 8, else 2.
  static int typoTolerance(String term) {
    final n = term.replaceAll(' ', '').length;
    if (n <= 4) return 0;
    if (n <= 8) return 1;
    return 2;
  }

  /// Lower case, accents removed, punctuation to spaces, single spaces.
  static String normalize(String s) {
    final lower = s.toLowerCase();
    final b = StringBuffer();
    for (final rune in lower.runes) {
      final ch = String.fromCharCode(rune);
      b.write(_fold[ch] ?? ch);
    }
    return b
        .toString()
        .replaceAll(RegExp(r"[^\p{L}\p{N}]+", unicode: true), ' ')
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  static List<String> _tokens(String s, Set<String> ignore) => [
    for (final t in normalize(s).split(' '))
      if (t.isNotEmpty && !ignore.contains(t)) t,
  ];

  /// Optimal string alignment distance (Damerau–Levenshtein with adjacent
  /// transpositions). Stops early once every path exceeds [limit].
  static int editDistance(String a, String b, {int? limit}) {
    if (a == b) return 0;
    final max = limit ?? math.max(a.length, b.length);
    if ((a.length - b.length).abs() > max) return max + 1;
    var prev2 = List<int>.filled(b.length + 1, 0);
    var prev = List<int>.generate(b.length + 1, (j) => j);
    var cur = List<int>.filled(b.length + 1, 0);
    for (var i = 1; i <= a.length; i++) {
      cur[0] = i;
      var rowMin = cur[0];
      for (var j = 1; j <= b.length; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        var v = math.min(
          math.min(prev[j] + 1, cur[j - 1] + 1),
          prev[j - 1] + cost,
        );
        if (i > 1 &&
            j > 1 &&
            a.codeUnitAt(i - 1) == b.codeUnitAt(j - 2) &&
            a.codeUnitAt(i - 2) == b.codeUnitAt(j - 1)) {
          v = math.min(v, prev2[j - 2] + 1);
        }
        cur[j] = v;
        rowMin = math.min(rowMin, v);
      }
      if (rowMin > max) return max + 1;
      final t = prev2;
      prev2 = prev;
      prev = cur;
      cur = t;
    }
    return prev[b.length];
  }

  static const _fold = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ä': 'a',
    'ã': 'a',
    'å': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'ö': 'o',
    'õ': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ñ': 'n',
    'ç': 'c',
    'ß': 'ss',
    'æ': 'ae',
    'œ': 'oe',
  };
}

class _Target {
  _Target(this.tokens, {this.componentIndex, this.distractorIndex});
  final List<String> tokens;
  final int? componentIndex;
  final int? distractorIndex;
}

class _Match {
  _Match(this.start, this.length, this.target, this.distance);
  final int start;
  final int length;
  final _Target target;
  final int distance;
}
