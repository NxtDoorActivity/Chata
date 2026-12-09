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
  e = e.withDraft(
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
  return e.withDraft(e.filledNote(generated(e)));
}

Map<SoapSection, List<String>> generated(Encounter e) => e.noteFromEncounter(
  impressionLine: (i) => 'Impression: $i',
  differentialsLine: (d) => 'Differentials: $d',
);

DocumentationResult doc(Encounter e) =>
    CaseScorer.score(demo, e).documentation!;

Encounter withNote(Encounter e, Map<SoapSection, String> note) =>
    e.withDraft(e.draft.copyWith(note: note));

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

    test('spoken input is recorded; guided questions never are', () {
      var e = Encounter(demo)
          .ask('where does it hurt', testNow, spoken: true)
          .ask('', testNow, intentId: 'h.onset', spoken: true)
          .request('hawkins', testNow, spoken: true);
      e = Encounter.fromJson(demo, e.toJson());
      expect([for (final x in e.events) x.spoken], [true, false, true]);
    });

    test('recognizer hints give nothing away', () {
      final hints = Encounter(demo).questionPhrases.join(' ').toLowerCase();
      for (final h in demo.history) {
        expect(hints, isNot(contains(h.reply.toLowerCase())));
      }
      for (final word in ['tendin', 'tubercle', 'positive', 'arc']) {
        expect(hints, isNot(contains(word)), reason: word);
      }
    });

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

  group('difficulty', () {
    Encounter at(CaseDifficulty d) => Encounter(demo, difficulty: d);

    test('guidance narrows from beginner to advanced', () {
      final beginner = at(CaseDifficulty.beginner);
      expect(beginner.suggestionsShownByDefault, isTrue);
      expect(beginner.showsTeachingNotes, isTrue);
      expect(
        beginner.examOptions.map((x) => x.relevance),
        isNot(contains(Relevance.unnecessary)),
      );

      final intermediate = at(CaseDifficulty.intermediate);
      expect(intermediate.suggestedQuestions, isNotEmpty);
      expect(intermediate.suggestionsShownByDefault, isFalse);
      expect(intermediate.examOptions, hasLength(demo.exam.length));

      final advanced = at(CaseDifficulty.advanced);
      expect(advanced.suggestedQuestions, isEmpty);
      expect(advanced.examOptions, isEmpty);
      expect(advanced.examByRecall, isTrue);
      expect(advanced.showsTeachingNotes, isFalse);
    });

    test('difficulty is fixed once the encounter starts', () {
      final e = at(CaseDifficulty.beginner);
      expect(
        e.withDifficulty(CaseDifficulty.advanced).difficulty,
        CaseDifficulty.advanced,
      );
      expect(
        () => e
            .ask('Where does it hurt?', testNow)
            .withDifficulty(CaseDifficulty.advanced),
        throwsStateError,
      );
    });

    test('assessments named from memory map to the case list', () {
      String? named(String request) =>
          ExamMatcher.match(demo.exam, request).item?.id;
      expect(named('Hawkins'), 'x.st_hawkins');
      expect(named('hawkins-kennedy test'), 'x.st_hawkins');
      expect(named('palpate the AC joint'), 'x.palp_ac');
      expect(named("Neer's test"), 'x.st_neer');
      expect(named('neers'), 'x.st_neer');
      expect(named('empty can'), 'x.st_empty_can');
      expect(named('ER strength'), 'x.mmt_er');
      expect(named('passive abduction'), 'x.rom_abduction_passive');
      expect(named('Lachman test'), isNull);
      expect(named(''), isNull);
    });

    test('a name that fits two assessments is ambiguous', () {
      final items = [
        for (final id in ['a', 'b'])
          ExamItem.fromJson({
            'id': id,
            'category': 'specialTest',
            'label': 'Test $id',
            'aliases': ['shared'],
            'result': 'R',
          }),
      ];
      expect(ExamMatcher.match(items, 'shared').kind, MatchKind.ambiguous);
    });

    test('recalled assessments reveal only what the case has', () {
      var e = at(CaseDifficulty.advanced)
          .request('Lachman test', testNow)
          .request('hawkins', testNow)
          .request('Hawkins–Kennedy', testNow);
      expect(e.performed.map((x) => x.id), ['x.st_hawkins']);
      expect(e.discovered, hasLength(1));
      expect(e.examRequests.map((r) => (r.item?.id, r.repeat)), [
        (null, false),
        ('x.st_hawkins', false),
        ('x.st_hawkins', true),
      ]);
      expect(e.describe(e.events.first), 'Lachman test');

      e = Encounter.fromJson(demo, e.toJson());
      expect(e.difficulty, CaseDifficulty.advanced);
      expect(e.performed, hasLength(1));
      expect(e.examRequests.last.repeat, isTrue);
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

  group('SOAP documentation', () {
    test('filling uses only findings the learner obtained', () {
      var e = Encounter(demo).ask('Where does it hurt?', testNow);
      var lines = generated(e);
      expect(lines[SoapSection.subjective], [
        'Pain over the lateral shoulder and upper arm',
      ]);
      expect(lines[SoapSection.objective], isEmpty);

      e = e.perform('x.st_neer', testNow);
      lines = generated(e);
      expect(lines[SoapSection.objective], [
        "Neer's test: Positive: pain at end of passive flexion.",
      ]);
      expect(lines.values.expand((l) => l).join(), isNot(contains('Hawkins')));
    });

    test('filling keeps learner text and adds nothing twice', () {
      var e = Encounter(demo).ask('Where does it hurt?', testNow);
      e = withNote(e, {SoapSection.subjective: 'Volleyball athlete.'});
      e = e.withDraft(e.filledNote(generated(e)));
      e = e.withDraft(e.filledNote(generated(e)));
      expect(
        e.draft.note[SoapSection.subjective],
        'Volleyball athlete.\nPain over the lateral shoulder and upper arm',
      );
      final lines = doc(e).note[SoapSection.subjective]!;
      expect(lines[0].fromExamination, isFalse);
      expect(lines[1].fromExamination, isTrue);
    });

    test('a complete filled note documents every rubric item', () {
      final d = doc(strongRun());
      expect(d.missing, isEmpty);
      expect(d.score, 1);
      expect(
        d.note[SoapSection.objective]!.every((l) => l.fromExamination),
        isTrue,
      );
    });

    test('an empty note scores zero', () {
      expect(doc(Encounter(demo)).score, 0);
      expect(doc(Encounter(demo)).isEmpty, isTrue);
    });

    test('findings documented without being assessed are flagged', () {
      final d = doc(
        withNote(Encounter(demo), {
          SoapSection.objective: 'Hawkins positive. Painful arc.',
        }),
      );
      expect(d.unassessed.map((i) => i.id), ['doc.arc', 'doc.hawkins']);
      expect(d.documented, isEmpty);
      expect(d.score, 0);
    });

    test('listed findings count, but not in a clause with a conflict', () {
      var e = Encounter(demo);
      for (final id in ['x.st_hawkins', 'x.st_neer', 'x.st_empty_can']) {
        e = e.perform(id, testNow);
      }
      List<String> documented(String text) => [
        for (final i in doc(
          withNote(e, {SoapSection.objective: text}),
        ).documented)
          i.id,
      ];
      expect(
        documented("Hawkins–Kennedy, Neer's and empty can tests positive."),
        ['doc.hawkins', 'doc.neer', 'doc.empty_can'],
      );
      expect(documented("Hawkins negative, Neer's positive."), ['doc.neer']);
      expect(documented('Hawkins, Neer and empty can: one negative.'), isEmpty);
      expect(documented("Hawkins negative. Neer's positive."), ['doc.neer']);
    });

    test('statements that contradict the case are flagged', () {
      final e = Encounter(demo).perform('x.st_drop_arm', testNow);
      final d = doc(
        withNote(e, {SoapSection.objective: 'Drop arm test positive.'}),
      );
      expect(d.inaccurate.single.feedback, contains('negative'));
    });

    test('documentation counts in the overall score', () {
      final e = strongRun();
      final noNote = withNote(e, const {});
      final r = CaseScorer.score(demo, noNote);
      expect(r.section(ReportSection.documentation), 0);
      expect(r.overall, lessThan(1));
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

    test('documentation sources exist and the example note is complete', () {
      final ids = {
        for (final h in demo.history) h.id,
        for (final x in demo.exam) x.id,
      };
      for (final i in demo.documentation.items) {
        if (i.source != null) expect(ids, contains(i.source), reason: i.id);
      }
      final example = withNote(strongRun(), demo.documentation.example);
      final d = doc(example);
      expect(d.missing.map((i) => i.id), isEmpty);
      expect(d.inaccurate, isEmpty);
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
