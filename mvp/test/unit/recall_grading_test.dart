import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_sports_medicine/features/learn/domain/recall_grading.dart';

const nerve = AnswerRubric(
  id: 'r.nerve',
  ignoreWords: ['the', 'nerve', 'n'],
  components: [
    AnswerComponent(
      id: 'axillary',
      display: 'Axillary nerve',
      accepted: ['axillary nerve', 'axillary', 'circumflex nerve'],
    ),
  ],
  distractors: [
    Distractor(
      forms: ['suprascapular nerve', 'suprascapular'],
      feedback: 'Suprascapular supplies supraspinatus and infraspinatus.',
    ),
  ],
);

const cuff = AnswerRubric(
  id: 'r.cuff',
  partialCredit: true,
  ignoreWords: ['the', 'and', 'muscle', 'muscles', 'm'],
  components: [
    AnswerComponent(
      id: 'ss',
      display: 'Supraspinatus',
      accepted: ['supraspinatus'],
    ),
    AnswerComponent(
      id: 'is',
      display: 'Infraspinatus',
      accepted: ['infraspinatus'],
    ),
    AnswerComponent(
      id: 'tm',
      display: 'Teres minor',
      accepted: ['teres minor'],
    ),
    AnswerComponent(
      id: 'sc',
      display: 'Subscapularis',
      accepted: ['subscapularis'],
    ),
  ],
  distractors: [
    Distractor(forms: ['teres major'], feedback: 'Not a rotator cuff muscle.'),
    Distractor(forms: ['deltoid'], feedback: 'Not a rotator cuff muscle.'),
  ],
);

const cox = AnswerRubric(
  id: 'r.cox',
  ignoreWords: ['the', 'enzyme', 'enzymes'],
  components: [
    AnswerComponent(
      id: 'cox',
      display: 'Cyclooxygenase (COX)',
      accepted: ['cyclooxygenase', 'cox', 'cox 1', 'cox 2'],
    ),
  ],
  distractors: [
    Distractor(
      forms: ['lipoxygenase', 'lox'],
      feedback: 'Not the NSAID target.',
    ),
  ],
);

RecallGrade g(AnswerRubric r, String a) => RecallGrader.grade(r, a);

void main() {
  group('normalization', () {
    test('case, accents, punctuation and spacing', () {
      expect(
        RecallGrader.normalize('  Músculo   SUPRA-espinoso! '),
        'musculo supra espinoso',
      );
      expect(RecallGrader.normalize('COX-2'), 'cox 2');
    });
  });

  group('edit distance', () {
    test('counts substitutions, insertions and transpositions', () {
      expect(RecallGrader.editDistance('axillary', 'axillary'), 0);
      expect(RecallGrader.editDistance('axilary', 'axillary'), 1);
      expect(RecallGrader.editDistance('axlilary', 'axillary'), 1);
      expect(RecallGrader.editDistance('infraspinatus', 'supraspinatus'), 3);
    });
  });

  group('single answer', () {
    test('accepts the term, synonyms and filler words', () {
      for (final a in [
        'Axillary',
        'the axillary nerve',
        'AXILLARY N.',
        'circumflex nerve',
      ]) {
        expect(g(nerve, a).outcome, AnswerOutcome.correct, reason: a);
      }
    });

    test('accepts small typos and flags the spelling', () {
      final r = g(nerve, 'axilary nerve');
      expect(r.outcome, AnswerOutcome.correct);
      expect(r.components.single.spellingCorrected, isTrue);
    });

    test('rejects wrong answers and explains known ones', () {
      final r = g(nerve, 'suprascapular');
      expect(r.outcome, AnswerOutcome.incorrect);
      expect(r.distractorsHit.single.feedback, contains('Suprascapular'));
      expect(g(nerve, 'radial nerve').outcome, AnswerOutcome.incorrect);
      expect(g(nerve, '').outcome, AnswerOutcome.incorrect);
    });

    test('hedging between a right and a wrong answer earns nothing', () {
      final r = g(nerve, 'axillary or suprascapular');
      expect(r.outcome, AnswerOutcome.incorrect);
      expect(r.components.single.hedged, isTrue);
    });

    test('short terms and abbreviations must match exactly', () {
      expect(g(cox, 'COX').outcome, AnswerOutcome.correct);
      expect(g(cox, 'COX-2').outcome, AnswerOutcome.correct);
      expect(g(cox, 'cyclo-oxygenase').outcome, AnswerOutcome.correct);
      expect(g(cox, 'cyclooxygenaze').outcome, AnswerOutcome.correct);
      expect(g(cox, 'lox').outcome, AnswerOutcome.incorrect);
      expect(g(cox, 'box').outcome, AnswerOutcome.incorrect);
    });
  });

  group('speech transcripts', () {
    test('split and joined words still match', () {
      expect(
        g(
          cuff,
          'supra spinatus infra spinatus teres minor and sub scapularis',
        ).outcome,
        AnswerOutcome.correct,
      );
      expect(
        g(cuff, 'supraspinatus infraspinatus teresminor subscapularis').score,
        1,
      );
    });

    test('a joined distractor is still a distractor', () {
      final r = g(cuff, 'supraspinatus infraspinatus teresmajor subscapularis');
      expect(r.score, lessThan(1));
      expect(r.distractorsHit, hasLength(1));
    });

    test('a mishearing within tolerance is credited with the spelling', () {
      final r = g(
        cuff,
        'super spinatus, infraspinatus, teres minor, subscapularis',
      );
      expect(r.score, 1);
      expect(
        r.components
            .firstWhere((c) => c.component.id == 'ss')
            .spellingCorrected,
        isTrue,
      );
    });
  });

  group('multi-part answer', () {
    test('full list in any order and separator', () {
      for (final a in [
        'supraspinatus, infraspinatus, teres minor, subscapularis',
        'Subscapularis and teres minor; infraspinatus / supraspinatus',
        'supraspinatus\ninfraspinatus\nteres minor\nsubscapularis',
      ]) {
        expect(g(cuff, a).outcome, AnswerOutcome.correct, reason: a);
      }
    });

    test('partial credit per part', () {
      final r = g(cuff, 'supraspinatus and infraspinatus');
      expect(r.outcome, AnswerOutcome.partial);
      expect(r.score, 0.5);
      expect(r.components.where((c) => c.credited).map((c) => c.component.id), [
        'ss',
        'is',
      ]);
    });

    test('a known wrong answer is not mistaken for a close right one', () {
      final r = g(cuff, 'teres major');
      expect(r.score, 0);
      expect(
        r.components.firstWhere((c) => c.component.id == 'tm').matchedText,
        isNull,
      );
      expect(r.distractorsHit, hasLength(1));
    });

    test(
      'wrong extra items cost credit, so listing everything does not pay',
      () {
        final r = g(
          cuff,
          'supraspinatus, infraspinatus, teres minor, subscapularis, teres major, deltoid',
        );
        expect(r.score, 0.5);
        expect(r.outcome, AnswerOutcome.partial);
      },
    );

    test('a part named twice is credited once', () {
      expect(
        g(
          cuff,
          'supraspinatus supraspinatus supraspinatus supraspinatus',
        ).score,
        0.25,
      );
    });

    test('similar muscle names stay distinct', () {
      expect(g(cuff, 'infraspinatus').components.first.credited, isFalse);
      expect(g(cuff, 'suprascapular').score, 0);
    });
  });

  test('without partial credit any missing part scores zero', () {
    final strict = AnswerRubric(id: 's', components: cuff.components);
    expect(
      g(strict, 'supraspinatus infraspinatus teres minor').outcome,
      AnswerOutcome.incorrect,
    );
  });

  test('rubrics parse from JSON', () {
    final r = AnswerRubric.fromJson({
      'id': 'x',
      'partialCredit': true,
      'ignoreWords': ['the'],
      'components': [
        {
          'id': 'a',
          'display': 'A',
          'accepted': ['alpha'],
          'weight': 2,
        },
      ],
      'distractors': [
        {
          'forms': ['beta'],
          'feedback': 'no',
        },
      ],
    });
    expect(r.components.single.weight, 2);
    expect(g(r, 'the alpha').outcome, AnswerOutcome.correct);
  });
}
