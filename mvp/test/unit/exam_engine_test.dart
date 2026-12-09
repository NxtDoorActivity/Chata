import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_sports_medicine/core/database/app_database.dart';
import 'package:mvp_sports_medicine/features/content/domain/content.dart';
import 'package:mvp_sports_medicine/features/exams/application/exam_providers.dart';
import 'package:mvp_sports_medicine/features/exams/domain/exam_blueprint.dart';
import 'package:mvp_sports_medicine/features/exams/domain/exam_question.dart';
import 'package:mvp_sports_medicine/features/exams/domain/exam_result.dart';
import 'package:mvp_sports_medicine/features/exams/domain/exam_session.dart';
import 'package:mvp_sports_medicine/features/learn/domain/curriculum.dart';
import 'package:mvp_sports_medicine/features/learn/domain/engagement.dart';
import 'package:mvp_sports_medicine/features/learn/domain/mastery.dart';
import 'package:mvp_sports_medicine/features/learn/domain/spaced_repetition.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../support/harness.dart';

final blueprint = ExamBlueprint.fromContent(
  loadPackage('assets/content/config/exam_blueprints_v1.json').items
      .firstWhere((i) => i.id == 'blueprint.boc'),
);
final questionPkg = loadPackage(
  'assets/content/demo/boc_demo_questions_v1.json',
);
final bank = [
  for (final i in questionPkg.items)
    if (i.type == 'examQuestion') ExamQuestion.fromContent(i),
];
final testlets = {
  for (final i in questionPkg.items)
    if (i.type == 'examTestlet') i.id: ExamTestlet.fromContent(i),
};

/// The bank without testlet questions, as most assembly tests use it.
final standalone = [
  for (final q in bank)
    if (q.testletId == null) q,
];
final byId = {for (final q in bank) q.id: q};

ExamSession newSession(
  ExamSpec spec, {
  String seed = 'seed',
  List<ExamQuestion>? from,
}) {
  final drawn = ExamAssembler.assemble(
    spec,
    blueprint,
    from ?? standalone,
    seed,
  );
  return ExamSession(
    id: seed,
    blueprintId: blueprint.id,
    spec: spec,
    questionIds: drawn.questionIds,
    optionOrders: drawn.optionOrders,
    startedAt: testNow,
    updatedAt: testNow,
  );
}

const practice = ExamSpec(
  kind: ExamKind.practice,
  mode: ExamMode.exam,
  formatId: 'quick',
  questionCount: 10,
);
const study = ExamSpec(
  kind: ExamKind.practice,
  mode: ExamMode.study,
  formatId: 'quick',
  questionCount: 10,
);
const baseline = ExamSpec(
  kind: ExamKind.baseline,
  mode: ExamMode.exam,
  formatId: 'baseline',
  questionCount: 100,
);

/// Answers every question; correctly for those [right] accepts.
ExamSession answerAll(ExamSession s, bool Function(ExamQuestion q) right) {
  for (final id in s.questionIds) {
    final q = byId[id]!;
    final wrong = q.options.firstWhere((o) => o.id != q.answer).id;
    s = s.answer(id, right(q) ? q.answer : wrong, testNow);
  }
  return s;
}

void main() {
  group('demo question bank', () {
    final demo = loadPackage('assets/content/demo/demo_content_v1.json');
    final lessons = [
      for (final i in demo.items)
        if (i.type == 'lesson') Lesson.fromContent(i),
    ];
    final objectiveIds = {
      for (final l in lessons) ...l.objectives.map((o) => o.id),
    };
    final subjectIds = {
      for (final i in demo.items)
        if (i.type == 'subject') i.payload['subjectId'],
    };

    test('every question is demo content for a blueprint domain', () {
      expect(bank, hasLength(31));
      expect(standalone, hasLength(25));
      expect(testlets, hasLength(2));
      for (final i in questionPkg.items) {
        expect(i.reviewStatus, ReviewStatus.demoUnreviewed, reason: i.id);
      }
      for (final d in blueprint.domains) {
        expect(standalone.where((q) => q.domainId == d.id), hasLength(5));
      }
    });

    test('questions are well formed and never cite references', () {
      for (final q in bank) {
        expect(q.options, hasLength(4), reason: q.id);
        expect(q.options.map((o) => o.id).toSet(), hasLength(4));
        expect(q.optionById(q.answer), isNotNull);
        expect(q.explanation, isNotEmpty);
        expect(q.references, isEmpty, reason: 'no invented citations');
        expect(subjectIds, contains(q.subjectId), reason: q.id);
        expect(objectiveIds, containsAll(q.objectiveIds), reason: q.id);
        if (q.region case final r?) {
          expect(blueprint.tagLabels['region'], contains(r), reason: q.id);
        }
        if (q.skill case final s?) {
          expect(blueprint.tagLabels['skill'], contains(s), reason: q.id);
        }
      }
    });

    test('a question whose answer is not an option is rejected', () {
      final item = questionPkg.items.first;
      expect(
        () => ExamQuestion.fromContent(
          ContentItem(
            id: item.id,
            type: item.type,
            version: 1,
            locale: 'en-US',
            reviewStatus: ReviewStatus.demoUnreviewed,
            payload: {...item.payload, 'answer': 'z'},
          ),
        ),
        throwsFormatException,
      );
    });
  });

  group('assembly', () {
    test('the baseline takes up to the configured number per domain', () {
      final s = newSession(baseline);
      expect(s.questionIds, hasLength(25));
      expect(s.questionIds.toSet(), hasLength(25));
      expect(s.shortfall, 75);
      for (final d in blueprint.domains) {
        expect(
          s.questionIds.where((id) => byId[id]!.domainId == d.id),
          hasLength(5),
        );
      }
    });

    test('is reproducible from its seed and varies between seeds', () {
      expect(
        newSession(practice).questionIds,
        newSession(practice).questionIds,
      );
      expect(
        newSession(practice).questionIds,
        isNot(newSession(practice, seed: 'other').questionIds),
      );
    });

    test('mixed exams share questions equally across domains', () {
      final s = newSession(practice);
      expect(s.questionIds, hasLength(10));
      for (final d in blueprint.domains) {
        expect(
          s.questionIds.where((id) => byId[id]!.domainId == d.id),
          hasLength(2),
        );
      }
    });

    test('a domain exam draws from that domain only', () {
      final s = newSession(
        const ExamSpec(
          kind: ExamKind.practice,
          mode: ExamMode.exam,
          formatId: 'domain',
          questionCount: 50,
          domainIds: ['boc.d3'],
        ),
      );
      expect(s.questionIds, hasLength(5));
      expect(s.shortfall, 45);
      expect(s.questionIds.every((id) => byId[id]!.domainId == 'boc.d3'), true);
    });

    test('a domain short of questions gives its share to the others', () {
      final small = [
        ...standalone.where((q) => q.domainId != 'boc.d1'),
        standalone.firstWhere((q) => q.domainId == 'boc.d1'),
      ];
      final s = newSession(practice, from: small);
      expect(s.questionIds, hasLength(10));
      expect(
        s.questionIds.where((id) => byId[id]!.domainId == 'boc.d1'),
        hasLength(1),
      );
    });

    test('options are shuffled per question but keep every option', () {
      final s = newSession(practice);
      for (final id in s.questionIds) {
        expect(s.optionOrders[id]!.toSet(), {
          for (final o in byId[id]!.options) o.id,
        });
      }
      expect(
        s.questionIds.any(
          (id) =>
              s.optionOrders[id]!.join() !=
              byId[id]!.options.map((o) => o.id).join(),
        ),
        true,
      );
    });
  });

  group('testlets', () {
    ExamSession withTestlets(ExamSpec spec, {String seed = 'seed'}) {
      final drawn = ExamAssembler.assemble(
        spec,
        blueprint,
        bank,
        seed,
        testlets: testlets,
      );
      return ExamSession(
        id: seed,
        blueprintId: blueprint.id,
        spec: spec,
        questionIds: drawn.questionIds,
        optionOrders: drawn.optionOrders,
        startedAt: testNow,
        updatedAt: testNow,
      );
    }

    /// The questions of each testlet appear together and in order.
    void expectWhole(ExamSession s) {
      for (final t in testlets.values) {
        final at = s.questionIds.indexOf(t.questionIds.first);
        if (at < 0) {
          expect(
            s.questionIds.toSet().intersection(t.questionIds.toSet()),
            isEmpty,
          );
          continue;
        }
        expect(
          s.questionIds.sublist(at, at + t.questionIds.length),
          t.questionIds,
        );
      }
    }

    test('demo testlets are well formed', () {
      for (final t in testlets.values) {
        expect(t.isDemo, true);
        expect(t.questionIds.length, greaterThanOrEqualTo(2));
        expect(t.scenario, isNotEmpty);
        expect(blueprint.domain(t.domainId), isNotNull);
        for (final id in t.questionIds) {
          expect(byId[id]!.testletId, t.id, reason: id);
        }
      }
      for (final q in bank.where((q) => q.testletId != null)) {
        expect(testlets[q.testletId]!.questionIds, contains(q.id));
      }
    });

    test('a testlet-only exam asks every scenario whole and in order', () {
      final s = withTestlets(
        const ExamSpec(
          kind: ExamKind.practice,
          mode: ExamMode.exam,
          formatId: 'testlets',
          questionCount: 6,
          testletsOnly: true,
        ),
      );
      expect(s.questionIds, hasLength(6));
      expect(s.questionIds.every((id) => byId[id]!.testletId != null), true);
      expectWhole(s);
    });

    test('mixed exams keep testlets whole and never exceed the count', () {
      for (final seed in ['a', 'b', 'c', 'd', 'e', 'f']) {
        final s = withTestlets(practice, seed: seed);
        expect(s.questionIds.length, lessThanOrEqualTo(10));
        expect(s.questionIds.length, greaterThanOrEqualTo(9));
        expect(s.questionIds.toSet(), hasLength(s.questionIds.length));
        expectWhole(s);
      }
    });

    test('a testlet counts in its own domain and fills the baseline share', () {
      final s = withTestlets(baseline);
      expectWhole(s);
      expect(s.questionIds, hasLength(31));
      final domainOnly = withTestlets(
        const ExamSpec(
          kind: ExamKind.practice,
          mode: ExamMode.exam,
          formatId: 'domain',
          questionCount: 50,
          domainIds: ['boc.d3'],
        ),
      );
      expect(
        domainOnly.questionIds,
        containsAll(
          testlets['examtestlet.boc.demo.heat_collapse']!.questionIds,
        ),
      );
      expect(domainOnly.questionIds, isNot(contains('examq.boc.demo.029')));
    });

    test('a custom exam can be limited to subjects', () {
      final s = withTestlets(
        const ExamSpec(
          kind: ExamKind.practice,
          mode: ExamMode.exam,
          formatId: 'custom',
          questionCount: 20,
          subjectIds: ['pharmacology', 'therapeutic_modalities'],
        ),
      );
      expect(s.questionIds.map((id) => byId[id]!.subjectId).toSet(), {
        'pharmacology',
        'therapeutic_modalities',
      });
      expect(s.questionIds, hasLength(3));
      expect(s.shortfall, 17);
    });

    test('a subject brings its whole scenario, combined with domains', () {
      final s = withTestlets(
        const ExamSpec(
          kind: ExamKind.practice,
          mode: ExamMode.exam,
          formatId: 'custom',
          questionCount: 20,
          subjectIds: ['healthcare_administration'],
          domainIds: ['boc.d3'],
        ),
      );
      expect(
        s.questionIds,
        testlets['examtestlet.boc.demo.heat_collapse']!.questionIds,
      );
      expect(
        ExamSpec.fromJson(
          const ExamSpec(
            kind: ExamKind.practice,
            mode: ExamMode.exam,
            formatId: 'custom',
            questionCount: 5,
            subjectIds: ['pharmacology'],
          ).toJson(),
        ).subjectIds,
        ['pharmacology'],
      );
    });

    test('a testlet missing a question is left out', () {
      final partial = [
        for (final q in bank)
          if (q.id != 'examq.boc.demo.030') q,
      ];
      final s = ExamAssembler.pool(
        const ExamSpec(
          kind: ExamKind.practice,
          mode: ExamMode.exam,
          formatId: 'testlets',
          questionCount: 6,
          testletsOnly: true,
        ),
        blueprint,
        partial,
        testlets: testlets,
      );
      expect(
        s.map((q) => q.id),
        testlets['examtestlet.boc.demo.heat_collapse']!.questionIds,
      );
    });

    test('results group by scenario', () {
      var s = withTestlets(
        const ExamSpec(
          kind: ExamKind.practice,
          mode: ExamMode.exam,
          formatId: 'testlets',
          questionCount: 6,
          testletsOnly: true,
        ),
      );
      s = answerAll(
        s,
        (q) => q.testletId == 'examtestlet.boc.demo.heat_collapse',
      );
      final r = ExamScorer.score(s, blueprint, byId);
      final heat = r.byTestlet.firstWhere(
        (g) => g.id == 'examtestlet.boc.demo.heat_collapse',
      );
      final ankle = r.byTestlet.firstWhere(
        (g) => g.id == 'examtestlet.boc.demo.ankle_inversion',
      );
      expect((heat.correct, heat.total), (3, 3));
      expect((ankle.correct, ankle.total), (0, 3));
      expect(
        r.domain('boc.d2')!.total,
        3,
        reason: 'questions keep their domains',
      );
    });
  });

  group('session', () {
    test('exam mode allows changing answers but gives no feedback', () {
      var s = newSession(practice);
      final id = s.currentId;
      final options = s.optionOrders[id]!;
      s = s.answer(id, options[0], testNow).answer(id, options[1], testNow);
      expect(s.answers[id], options[1]);
      expect(s.check(id, testNow).checked, isEmpty);
      expect(s.showHint(id, testNow).hinted, isEmpty);
      expect(s.clear(id, testNow).answers, isEmpty);
    });

    test('study mode locks an answer once checked and offers hints', () {
      var s = newSession(study);
      final id = s.currentId;
      final options = s.optionOrders[id]!;
      s = s.answer(id, options[0], testNow).check(id, testNow);
      expect(s.checked, {id});
      expect(s.answer(id, options[1], testNow).answers[id], options[0]);
      expect(s.clear(id, testNow).answers[id], options[0]);
      expect(s.showHint(s.questionIds[1], testNow).hinted, {s.questionIds[1]});
    });

    test('the baseline needs acknowledgment and never gives hints', () {
      var s = newSession(baseline);
      final id = s.currentId;
      expect(s.needsAcknowledgment, true);
      expect(s.answer(id, s.optionOrders[id]!.first, testNow).answers, isEmpty);
      expect(s.tick(5, testNow).elapsedSeconds, 0);
      s = s.acknowledge(testNow);
      expect(s.answer(id, s.optionOrders[id]!.first, testNow).answers, {
        id: s.optionOrders[id]!.first,
      });
      expect(s.allowsHints, false);
      expect(s.showHint(id, testNow).hinted, isEmpty);
    });

    test('an unknown option is ignored', () {
      final s = newSession(practice);
      expect(s.answer(s.currentId, 'z', testNow).answers, isEmpty);
    });

    test('flags toggle and navigation stays in range', () {
      var s = newSession(practice);
      s = s.toggleFlag(s.currentId, testNow);
      expect(s.flagged, {s.currentId});
      expect(s.toggleFlag(s.currentId, testNow).flagged, isEmpty);
      expect(s.goTo(-1, testNow).index, 0);
      expect(s.goTo(10, testNow).index, 0);
      expect(s.goTo(9, testNow).index, 9);
    });

    test('time is counted in total and per question, and can run out', () {
      var s = newSession(
        const ExamSpec(
          kind: ExamKind.practice,
          mode: ExamMode.exam,
          formatId: 'quick',
          questionCount: 10,
          timeLimitSeconds: 30,
        ),
      );
      s = s.tick(10, testNow).goTo(1, testNow).tick(15, testNow);
      expect(s.elapsedSeconds, 25);
      expect(s.questionSeconds, {s.questionIds[0]: 10, s.questionIds[1]: 15});
      expect(s.remainingSeconds, 5);
      expect(s.timeUp, false);
      expect(s.tick(10, testNow).remainingSeconds, 0);
      expect(s.tick(10, testNow).timeUp, true);
      expect(newSession(practice).remainingSeconds, isNull);
    });

    test('a submitted session cannot change', () {
      final s = newSession(practice).submit(testNow);
      final id = s.currentId;
      expect(s.answer(id, s.optionOrders[id]!.first, testNow), same(s));
      expect(s.toggleFlag(id, testNow), same(s));
      expect(s.tick(5, testNow), same(s));
    });

    test('survives a JSON round trip', () {
      var s = newSession(study).acknowledge(testNow);
      final id = s.currentId;
      s = s
          .answer(id, s.optionOrders[id]!.first, testNow)
          .check(id, testNow)
          .showHint(s.questionIds[1], testNow)
          .toggleFlag(id, testNow)
          .tick(7, testNow)
          .goTo(3, testNow)
          .submit(testNow);
      final back = ExamSession.fromJson(s.toJson());
      expect(back.toJson(), s.toJson());
      expect(back.submittedAt, testNow);
    });
  });

  group('results', () {
    test('score by domain, subject, region, skill and objective', () {
      var s = newSession(baseline).acknowledge(testNow);
      s = answerAll(s, (q) => q.domainId != 'boc.d2');
      final r = ExamScorer.score(s, blueprint, byId);
      expect(r.total, 25);
      expect(r.correct, 20);
      expect(r.byDomain.map((d) => d.id), [
        for (final d in blueprint.domains) d.id,
      ]);
      expect(r.domain('boc.d2')!.fraction, 0);
      expect(r.domain('boc.d1')!.fraction, 1);
      expect(r.bySubject.first.fraction, 0, reason: 'weakest first');
      final knee = r.byRegion.firstWhere((g) => g.id == 'knee');
      expect((knee.correct, knee.total), (2, 4));
      final tests = r.bySkill.firstWhere((g) => g.id == 'special_tests');
      expect((tests.correct, tests.total), (0, 3));
      final mcid = r.byObjective.firstWhere((g) => g.id == 'lo.ebp.mcid');
      expect((mcid.correct, mcid.total), (1, 1));
    });

    test('unanswered questions count as incorrect', () {
      var s = newSession(practice);
      s = s.answer(s.currentId, byId[s.currentId]!.answer, testNow);
      final r = ExamScorer.score(s.tick(40, testNow), blueprint, byId);
      expect((r.correct, r.total, r.unanswered), (1, 10, 9));
      expect(r.secondsPerAnswer, 40);
    });

    test('questions removed from the bank are reported, not scored', () {
      final s = newSession(practice);
      final r = ExamScorer.score(s, blueprint, {
        for (final id in s.questionIds.skip(2)) id: byId[id]!,
      });
      expect((r.total, r.missing), (8, 2));
    });

    test('the study plan lists weak domains first with missed objectives', () {
      var s = newSession(baseline).acknowledge(testNow);
      s = answerAll(
        s,
        (q) =>
            q.domainId == 'boc.d1' ||
            q.domainId == 'boc.d3' ||
            (q.domainId == 'boc.d2' && q.id != 'examq.boc.demo.010') ||
            (q.domainId == 'boc.d5' && q.id != 'examq.boc.demo.025'),
      );
      final plan = StudyPlan.from(ExamScorer.score(s, blueprint, byId));
      expect(plan.map((p) => p.domainId), ['boc.d4']);
      expect(plan.single.objectiveIds, ['lo.pharm.nsaid.mechanism']);

      final weaker = StudyPlan.from(
        ExamScorer.score(
          answerAll(
            newSession(baseline).acknowledge(testNow),
            (q) => q.domainId == 'boc.d1',
          ),
          blueprint,
          byId,
        ),
      );
      expect(weaker.map((p) => p.domainId), [
        'boc.d2',
        'boc.d3',
        'boc.d4',
        'boc.d5',
      ]);
      expect(weaker.first.objectiveIds, ['lo.anatomy.rc.actions']);
    });

    test('domains are compared with an earlier result', () {
      final first = ExamScorer.score(
        answerAll(newSession(baseline).acknowledge(testNow), (_) => false),
        blueprint,
        byId,
      );
      final later = ExamScorer.score(
        answerAll(newSession(baseline).acknowledge(testNow), (q) {
          return q.domainId == 'boc.d1';
        }),
        blueprint,
        byId,
      );
      final changes = compareDomains(first, later);
      expect(changes, hasLength(5));
      expect(changes.first.delta, 1);
      expect(changes.last.delta, 0);
    });
  });

  group('progress', () {
    test('exam evidence alone gives at most Developing', () {
      final m = Mastery.of(
        objectiveId: 'o',
        itemCount: 3,
        items: const [],
        today: LocalDay.of(testNow),
        examScores: const [1, 1, 1],
      );
      expect(m.level, MasteryLevel.developing);
      expect(m.examCount, 3);
      expect(m.accuracy, 1);
    });

    test('exam answers earn exercise XP once per question per day', () {
      ActivityRecord a(String id, double score, DateTime at) => ActivityRecord(
        exerciseId: id,
        answeredAt: at,
        score: score,
        kind: ActivityKind.examQuestion,
      );
      final full = Xp.of(ActivityKind.exercise, 1);
      expect(Xp.of(ActivityKind.examQuestion, 1), full);
      expect(
        Xp.total([
          a('q', 1, testNow),
          a('q', 1, testNow.add(const Duration(hours: 1))),
          a('q', 1, testNow.add(const Duration(days: 1))),
        ]),
        full * 2,
      );
    });
  });

  group('storage', () {
    sqfliteFfiInit();
    late AppDatabase db;
    late SqfliteExamSessionRepository repo;

    setUp(() async {
      db = await AppDatabase.open(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      repo = SqfliteExamSessionRepository(db);
    });
    tearDown(() => db.close());

    test('saves, resumes and keeps submitted sessions', () async {
      var s = newSession(practice);
      s = s.answer(s.currentId, s.optionOrders[s.currentId]!.first, testNow);
      await repo.save(s);
      expect((await repo.active(blueprint.id))!.toJson(), s.toJson());

      final done = s.submit(testNow);
      await repo.save(done, correct: 1, total: 10);
      expect(await repo.active(blueprint.id), isNull);
      expect((await repo.submitted()).single.id, done.id);

      await repo.discard(done.id);
      expect(await repo.submitted(blueprint.id), hasLength(1));
    });

    test('discarding removes only an unsubmitted session', () async {
      final s = newSession(practice, seed: 'open');
      await repo.save(s);
      await repo.discard(s.id);
      expect(await repo.session(s.id), isNull);
    });
  });
}
