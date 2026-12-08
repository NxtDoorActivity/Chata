import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_sports_medicine/features/learn/domain/curriculum.dart';
import 'package:mvp_sports_medicine/features/learn/domain/exercise_grading.dart';

Exercise parse(Map<String, dynamic> j) => Exercise.fromJson({
  'prompt': 'Prompt',
  'explanation': 'Why',
  'objectiveIds': <String>[],
  ...j,
});

void main() {
  group('helpers', () {
    test('stable shuffle is reproducible and never returns the input', () {
      final items = List.generate(6, (i) => i);
      expect(stableShuffle(items, 'a'), stableShuffle(items, 'a'));
      expect(stableShuffle(items, 'a').toSet(), items.toSet());
      for (final seed in ['a', 'b', 'c', 'ex.1', 'ex.2', '']) {
        expect(stableShuffle(items, seed), isNot(items), reason: seed);
        expect(stableShuffle([1, 2], seed), [2, 1], reason: seed);
      }
      expect(stableShuffle([7], 'x'), [7]);
    });

    test('longest increasing run', () {
      expect(longestIncreasingRun([]), 0);
      expect(longestIncreasingRun([0, 1, 2, 3]), 4);
      expect(longestIncreasingRun([3, 2, 1, 0]), 1);
      expect(longestIncreasingRun([4, 0, 1, 2, 3]), 4);
      expect(longestIncreasingRun([1, 0, 3, 2, 4]), 3);
    });

    test('score outcome', () {
      expect(scoreOutcome(1, partial: false), (1.0, AnswerOutcome.correct));
      expect(scoreOutcome(0.5, partial: true), (0.5, AnswerOutcome.partial));
      expect(scoreOutcome(0.5, partial: false), (0.0, AnswerOutcome.incorrect));
      expect(scoreOutcome(0, partial: true), (0.0, AnswerOutcome.incorrect));
    });
  });

  group('matching', () {
    final e = parse({
      'id': 'ex.match',
      'kind': 'matching',
      'partialCredit': true,
      'pairs': [
        {'id': 'a', 'prompt': 'A', 'answer': 'alpha'},
        {'id': 'b', 'prompt': 'B', 'answer': 'beta'},
        {'id': 'c', 'prompt': 'C', 'answer': 'gamma'},
      ],
      'extraAnswers': [
        {'id': 'x', 'text': 'delta'},
      ],
      'misconceptions': [
        {'pairId': 'a', 'answerId': 'b', 'text': 'A is not beta'},
      ],
    }) as MatchingExercise;

    test('answers include extras in a stable shuffled order', () {
      expect(e.answers.map((a) => a.id).toSet(), {'a', 'b', 'c', 'x'});
      expect(e.answers.map((a) => a.id), isNot(['a', 'b', 'c', 'x']));
    });

    test('all pairs right is correct', () {
      final g = e.grade({'a': 'a', 'b': 'b', 'c': 'c'});
      expect(g.outcome, AnswerOutcome.correct);
      expect(g.correctPairIds, {'a', 'b', 'c'});
      expect(g.misconceptions, isEmpty);
    });

    test('partial credit per pair, with targeted misconception', () {
      final g = e.grade({'a': 'b', 'b': 'a', 'c': 'c'});
      expect(g.score, closeTo(1 / 3, 1e-9));
      expect(g.outcome, AnswerOutcome.partial);
      expect(g.misconceptions, ['A is not beta']);
    });

    test('a distractor or a missing pair earns nothing for that pair', () {
      final g = e.grade({'a': 'x', 'c': 'c'});
      expect(g.correctPairIds, {'c'});
    });

    test('without partial credit only a full match scores', () {
      final strict = parse({
        'id': 'ex.strict',
        'kind': 'matching',
        'pairs': [
          {'id': 'a', 'prompt': 'A', 'answer': 'alpha'},
          {'id': 'b', 'prompt': 'B', 'answer': 'beta'},
        ],
      }) as MatchingExercise;
      expect(strict.grade({'a': 'a', 'b': 'a'}).score, 0);
      expect(strict.grade({'a': 'a', 'b': 'b'}).score, 1);
    });
  });

  group('sequence', () {
    SequenceExercise seq({bool partial = true}) => parse({
      'id': 'ex.seq',
      'kind': 'sequence',
      'partialCredit': partial,
      'items': [
        for (final id in ['1', '2', '3', '4', '5'])
          {'id': id, 'text': 'Step $id'},
      ],
    }) as SequenceExercise;

    test('starts shuffled and the right order is correct', () {
      final e = seq();
      expect(e.initialOrder.map((o) => o.id), isNot(['1', '2', '3', '4', '5']));
      final g = e.grade(['1', '2', '3', '4', '5']);
      expect(g.outcome, AnswerOutcome.correct);
      expect(g.inPlace, everyElement(isTrue));
    });

    test('one misplaced item costs one item, not the rest', () {
      final g = seq().grade(['5', '1', '2', '3', '4']);
      expect(g.score, closeTo(0.8, 1e-9));
      expect(g.outcome, AnswerOutcome.partial);
      expect(g.inPlace, everyElement(isFalse));
    });

    test('swapped neighbours', () {
      final g = seq().grade(['2', '1', '3', '4', '5']);
      expect(g.score, closeTo(0.8, 1e-9));
      expect(g.inPlace, [false, false, true, true, true]);
    });

    test('invalid orders score zero', () {
      expect(seq().grade(['1', '2', '3']).score, 0);
      expect(seq().grade(['1', '1', '2', '3', '4']).score, 0);
      expect(seq().grade(['1', '2', '3', '4', '9']).score, 0);
    });

    test('without partial credit only the full order scores', () {
      expect(seq(partial: false).grade(['2', '1', '3', '4', '5']).score, 0);
    });
  });

  group('cloze', () {
    final e = parse({
      'id': 'ex.cloze',
      'kind': 'cloze',
      'partialCredit': true,
      'text': 'Under the {{h}} hypothesis, compare with the {{m}}.',
      'blanks': [
        {
          'id': 'h',
          'display': 'null',
          'accepted': ['null'],
          'distractors': [
            {
              'forms': ['alternative'],
              'feedback': 'Not the alternative.',
            },
          ],
        },
        {
          'id': 'm',
          'display': 'minimal clinically important difference',
          'accepted': ['minimal clinically important difference', 'mcid'],
        },
      ],
    }) as ClozeExercise;

    test('segments keep text and blanks in reading order', () {
      expect(e.blankOrder, ['h', 'm']);
      expect(
        e.segments.map((s) => s.isBlank ? '[${s.value}]' : s.value).join(),
        'Under the [h] hypothesis, compare with the [m].',
      );
    });

    test('abbreviations and spelling slips are accepted', () {
      final g = e.grade({'h': 'Null', 'm': 'MCID'});
      expect(g.outcome, AnswerOutcome.correct);
      final spelled = e.grade({
        'h': 'null',
        'm': 'minimal clinicaly important diference',
      });
      expect(spelled.score, 1);
      expect(spelled.blanks['m']!.components.single.spellingCorrected, isTrue);
    });

    test('each blank earns its share; distractors give feedback', () {
      final g = e.grade({'h': 'alternative', 'm': 'mcid'});
      expect(g.score, 0.5);
      expect(g.outcome, AnswerOutcome.partial);
      expect(
        g.blanks['h']!.distractorsHit.single.feedback,
        'Not the alternative.',
      );
    });

    test('empty blanks score zero', () {
      expect(e.grade({}).score, 0);
      expect(e.grade({}).outcome, AnswerOutcome.incorrect);
    });
  });
}
