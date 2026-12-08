import 'recall_grading.dart';

export 'recall_grading.dart' show AnswerOutcome;

/// Full marks are correct, anything above zero is partial. Without partial
/// credit only full marks count.
(double, AnswerOutcome) scoreOutcome(double raw, {required bool partial}) {
  final score = !partial && raw < 1 ? 0.0 : raw.clamp(0.0, 1.0);
  return (
    score,
    score >= 1
        ? AnswerOutcome.correct
        : score > 0
        ? AnswerOutcome.partial
        : AnswerOutcome.incorrect,
  );
}

/// Shuffles [items] reproducibly from [seed] so a learner sees the same
/// starting arrangement every time (and tests are deterministic). The result
/// never equals the input when it has more than one distinct position.
List<T> stableShuffle<T>(List<T> items, String seed) {
  // FNV-1a: String.hashCode is not guaranteed stable across runs.
  var h = 0x811c9dc5;
  for (final c in seed.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xffffffff;
  }
  int next() {
    h = (h * 1103515245 + 12345) & 0x7fffffff;
    return h;
  }

  final out = List.of(items);
  for (var i = out.length - 1; i > 0; i--) {
    final j = next() % (i + 1);
    final t = out[i];
    out[i] = out[j];
    out[j] = t;
  }
  if (out.length > 1 && _sameOrder(out, items)) {
    out.add(out.removeAt(0));
  }
  return out;
}

bool _sameOrder<T>(List<T> a, List<T> b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Length of the longest increasing subsequence: how many items already sit
/// in the right order relative to each other.
int longestIncreasingRun(List<int> xs) {
  final tails = <int>[];
  for (final x in xs) {
    var lo = 0, hi = tails.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (tails[mid] < x) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    if (lo == tails.length) {
      tails.add(x);
    } else {
      tails[lo] = x;
    }
  }
  return tails.length;
}

class MatchGrade {
  const MatchGrade({
    required this.score,
    required this.outcome,
    required this.correctPairIds,
    required this.misconceptions,
  });

  final double score;
  final AnswerOutcome outcome;
  final Set<String> correctPairIds;

  /// Feedback for specific wrong pairings the learner made.
  final List<String> misconceptions;
}

class SequenceGrade {
  const SequenceGrade({
    required this.score,
    required this.outcome,
    required this.inPlace,
  });

  final double score;
  final AnswerOutcome outcome;

  /// Per position of the learner's order: whether that item is where it
  /// belongs.
  final List<bool> inPlace;
}

class ClozeGrade {
  const ClozeGrade({
    required this.score,
    required this.outcome,
    required this.blanks,
  });

  final double score;
  final AnswerOutcome outcome;
  final Map<String, RecallGrade> blanks;
}
