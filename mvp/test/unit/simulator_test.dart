import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_sports_medicine/features/content/domain/content.dart';
import 'package:mvp_sports_medicine/features/simulator/domain/case_report.dart';
import 'package:mvp_sports_medicine/features/simulator/domain/clinical_case.dart';
import 'package:mvp_sports_medicine/features/simulator/domain/encounter.dart';
import 'package:mvp_sports_medicine/features/simulator/domain/intent_matcher.dart';

import '../support/harness.dart';

final pkg = loadPackage('assets/content/demo/demo_content_v1.json');
final demo = ClinicalCase.fromContent(
  pkg.items.firstWhere((i) => i.type == 'clinicalCase'),
);

String? intentOf(String question) =>
    IntentMatcher.match(demo.history, question).intent?.id;

/// A thorough, safe run of the demo case.
Encounter strongRun() {
  var e = Encounter(demo);
  for (final h in demo.history) {
    e = e.ask(h.prompt, testNow, intentId: h.id);
  }
  for (final x in demo.exam) {
    e = e.perform(x.id, testNow);
  }
  return e.withDraft(
    EncounterDraft(
      impression: 'Rotator cuff tendinopathy',
      differentials: 'SLAP lesion\nrotator cuff tear',
      evidence: demo.keyEvidence,
      management: {
        for (final m in demo.management)
          if (m.kind == ManagementKind.appropriate) m.id,
      },
    ),
  );
}

void main() {
  group('question interpretation', () {
    test('equivalent phrasings get the same answer', () {
      for (final q in [
        'When did the pain start?',
        'when did this begin',
        'How long has it been hurting?',
        'onset?',
        'When did it strat', // typo
      ]) {
        expect(intentOf(q), 'h.onset', reason: q);
      }
      for (final q in [
        'Any numbness?',
        'Do you have tingling in your hand?',
        'pins and needles?',
      ]) {
        expect(intentOf(q), 'h.numbness', reason: q);
      }
      expect(intentOf('Where does it hurt?'), 'h.location');
      expect(intentOf('What makes it worse?'), 'h.aggravating');
      expect(intentOf('Does it wake you at night?'), 'h.night');
    });

    test('more specific intents win', () {
      expect(intentOf('Have you hurt this shoulder before?'), 'h.prior');
      expect(intentOf('Do you have any medical conditions?'), 'h.medical');
    });

    test('unsupported questions are never answered', () {
      for (final q in ['Do you smoke?', 'What is your favourite colour?', '']) {
        expect(
          IntentMatcher.match(demo.history, q).kind,
          MatchKind.unrecognized,
          reason: q,
        );
      }
    });

    test('a question about two things is ambiguous, not guessed', () {
      expect(
        IntentMatcher.match(
          demo.history,
          'What makes it better or worse?',
        ).kind,
        MatchKind.ambiguous,
      );
    });

    test('every guided question means its own intent when typed', () {
      for (final h in demo.history) {
        expect(intentOf(h.prompt), h.id, reason: h.prompt);
      }
    });
  });

  group('encounter', () {
    test('findings stay hidden until asked or assessed', () {
      var e = Encounter(demo);
      expect(e.discovered, isEmpty);
      expect(e.performed, isEmpty);

      e = e.ask('Do you smoke?', testNow);
      expect(e.exchanges.single.intent, isNull);
      expect(e.discovered, isEmpty);

      e = e.perform('x.st_hawkins', testNow);
      expect(e.discovered.single.text, contains('Positive'));
      expect(e.isPerformed('x.st_neer'), isFalse);
    });

    test(
      'asking again gives the same answer; assessments are recorded once',
      () {
        var e = Encounter(demo)
            .ask('Where does it hurt?', testNow)
            .ask('Where exactly is the pain?', testNow)
            .perform('x.palp_ac', testNow)
            .perform('x.palp_ac', testNow);
        expect(e.exchanges[0].intent, same(e.exchanges[1].intent));
        expect(e.askedIntents, {'h.location'});
        expect(e.performed, hasLength(1));
      },
    );

    test('unknown ids are rejected', () {
      expect(
        () => Encounter(demo).perform('x.nope', testNow),
        throwsArgumentError,
      );
      expect(
        () => Encounter(demo).ask('', testNow, intentId: 'h.nope'),
        throwsArgumentError,
      );
    });

    test('state round-trips through JSON', () {
      final e = strongRun().ask('Do you smoke?', testNow);
      final back = Encounter.fromJson(demo, e.toJson());
      expect(back.events, hasLength(e.events.length));
      expect(back.exchanges.last.match, MatchKind.unrecognized);
      expect(back.draft.evidence, e.draft.evidence);
      expect(
        CaseScorer.score(demo, back).overall,
        CaseScorer.score(demo, e).overall,
      );
    });
  });

  group('scoring', () {
    test('a thorough, safe run scores fully', () {
      final r = CaseScorer.score(demo, strongRun());
      expect(r.safety, isEmpty);
      expect(r.overall, closeTo(1, 1e-9));
      expect(r.impression.credit, 1);
      expect(r.missedExam, isEmpty);
    });

    test('order of examination does not matter', () {
      var a = Encounter(demo);
      var b = Encounter(demo);
      final ids = [for (final x in demo.exam) x.id];
      for (final id in ids) {
        a = a.perform(id, testNow);
      }
      for (final id in ids.reversed) {
        b = b.perform(id, testNow);
      }
      expect(
        CaseScorer.score(demo, a).section(ReportSection.exam),
        CaseScorer.score(demo, b).section(ReportSection.exam),
      );
    });

    test('extra normal assessments are not penalised', () {
      var focused = Encounter(demo);
      for (final x in demo.exam.where((x) => x.relevance == Relevance.key)) {
        focused = focused.perform(x.id, testNow);
      }
      final extra = focused.perform('x.palp_clavicle', testNow);
      expect(
        CaseScorer.score(demo, extra).section(ReportSection.exam),
        CaseScorer.score(demo, focused).section(ReportSection.exam),
      );
    });

    test(
      'impressions accept synonyms and partial alternatives, not hedges',
      () {
        double credit(String answer) => CaseScorer.score(
          demo,
          Encounter(demo).withDraft(EncounterDraft(impression: answer)),
        ).impression.credit;
        expect(credit('subacromial impingement'), 1);
        expect(credit('Supraspinatus tendonitis'), 1);
        expect(credit('rotator cuff tear'), 0.5);
        expect(credit('SLAP lesion'), 0);
        expect(credit('impingement or SLAP lesion'), 0);
        expect(credit(''), 0);
      },
    );

    test('differentials credit plausible entries up to the expected count', () {
      DifferentialResult d(String text) => CaseScorer.score(
        demo,
        Encounter(demo).withDraft(EncounterDraft(differentials: text)),
      ).differentials;
      expect(d('labral tear').score, 0.5);
      expect(d('labral tear, instability, biceps tendinitis').score, 1);
      final mixed = d('fracture\nsomething odd');
      expect(mixed.unlikelyNamed.single.id, 'fracture');
      expect(mixed.unmatched, ['something odd']);
      expect(mixed.score, 0);
    });

    test('evidence counts only findings actually obtained', () {
      final e = Encounter(demo)
          .withDraft(EncounterDraft(evidence: demo.keyEvidence));
      expect(CaseScorer.score(demo, e).evidenceCited, isEmpty);
    });

    test('an unsafe choice caps the overall score', () {
      final e = strongRun();
      final unsafe = e.withDraft(
        e.draft.copyWith(management: {...e.draft.management, 'play_through'}),
      );
      final r = CaseScorer.score(demo, unsafe);
      expect(r.safety.single.kind, SafetyIssueKind.unsafeAction);
      expect(r.capped, isTrue);
      expect(r.overall, demo.scoring.safetyCap);
    });

    test('missing a safety-critical action caps the score', () {
      final e = strongRun();
      final r = CaseScorer.score(
        demo,
        e.withDraft(
          e.draft.copyWith(
            management: {...e.draft.management}..remove('safety_net'),
          ),
        ),
      );
      expect(r.safety.single.kind, SafetyIssueKind.missedCritical);
      expect(r.overall, demo.scoring.safetyCap);
    });

    test('a missed red-flag question is reported without a cap', () {
      var e = Encounter(demo);
      for (final h in demo.history.where((h) => !h.redFlag)) {
        e = e.ask(h.prompt, testNow, intentId: h.id);
      }
      final r = CaseScorer.score(demo, e);
      expect(
        r.safety.where((s) => s.kind == SafetyIssueKind.missedRedFlag),
        hasLength(2),
      );
      expect(r.safety.where((s) => s.capsScore), isNotEmpty); // safety net
      expect(
        r.safety
            .where((s) => s.kind == SafetyIssueKind.missedRedFlag)
            .every((s) => !s.capsScore),
        isTrue,
      );
    });

    test('a contraindicated assessment caps the score', () {
      final c = ClinicalCase.fromContent(
        ContentItem(
          id: 'f',
          type: 'clinicalCase',
          version: 1,
          locale: 'en-US',
          reviewStatus: ReviewStatus.demoUnreviewed,
          payload: {
            'caseId': 'c',
            'history': const [],
            'exam': [
              {
                'id': 'x.load',
                'category': 'specialTest',
                'label': 'Weight-bearing test',
                'result': 'Not tolerated.',
                'relevance': 'contraindicated',
                'feedback': 'Do not load a suspected fracture.',
              },
            ],
            'reasoning': {'impressions': const [], 'keyEvidence': const []},
            'management': const [],
            'summary': '',
          },
        ),
      );
      final r = CaseScorer.score(c, Encounter(c).perform('x.load', testNow));
      expect(r.safety.single.kind, SafetyIssueKind.contraindicatedAssessment);
      expect(r.overall, lessThanOrEqualTo(c.scoring.safetyCap));
    });
  });

  group('demo case content', () {
    test('is unreviewed demo content tied to an existing intro', () {
      final item = pkg.items.firstWhere((i) => i.type == 'clinicalCase');
      expect(item.reviewStatus, ReviewStatus.demoUnreviewed);
      expect(
        pkg.items.where(
          (i) => i.type == 'clinicalCaseIntro' && i.id == demo.caseId,
        ),
        hasLength(1),
      );
    });

    test('ids are unique and key evidence exists', () {
      final ids = [
        for (final h in demo.history) h.id,
        for (final x in demo.exam) x.id,
      ];
      expect(ids.toSet(), hasLength(ids.length));
      expect(ids.toSet().containsAll(demo.keyEvidence), isTrue);
      final m = [for (final o in demo.management) o.id];
      expect(m.toSet(), hasLength(m.length));
    });

    test('guided questions and options give nothing away', () {
      for (final h in demo.history) {
        expect(h.prompt.toLowerCase(), isNot(contains('tendin')));
      }
      for (final x in demo.exam) {
        expect(x.label, isNot(contains(x.result)));
      }
    });

    test('each impression form credits its own impression', () {
      for (final i in demo.impressions) {
        for (final form in [i.display, ...i.accepted]) {
          final r = CaseScorer.score(
            demo,
            Encounter(demo).withDraft(EncounterDraft(impression: form)),
          );
          expect(r.impression.matched?.id, i.id, reason: form);
        }
      }
    });

    test('palpation items carry a finding; others do not', () {
      for (final x in demo.exam) {
        expect(
          x.palpation != null,
          x.category == ExamCategory.palpation,
          reason: x.id,
        );
      }
    });
  });
}
