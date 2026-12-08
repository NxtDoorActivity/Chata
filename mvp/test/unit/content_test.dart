import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_sports_medicine/features/content/data/content_repository.dart';
import 'package:mvp_sports_medicine/features/content/domain/content.dart';
import 'package:mvp_sports_medicine/features/exams/domain/exam_blueprint.dart';
import 'package:mvp_sports_medicine/features/learn/domain/curriculum.dart';
import 'package:mvp_sports_medicine/features/learn/domain/recall_grading.dart';

import '../support/harness.dart';

const demoAsset = 'assets/content/demo/demo_content_v1.json';
const blueprintAsset = 'assets/content/config/exam_blueprints_v1.json';

void main() {
  group('release policy', () {
    test('production installs only published content', () {
      for (final s in ReviewStatus.values) {
        expect(
          ContentReleasePolicy.allows(s, BuildChannel.production),
          s == ReviewStatus.published,
          reason: s.name,
        );
      }
    });

    test('archived content is never installed', () {
      for (final c in BuildChannel.values) {
        expect(ContentReleasePolicy.allows(ReviewStatus.archived, c), isFalse);
      }
    });

    test(
      'a production build installs nothing from the bundled packages',
      () async {
        final repo = InMemoryContentRepository();
        expect(
          await repo.importPackage(
            loadPackage(demoAsset),
            BuildChannel.production,
          ),
          0,
        );
        expect(
          await repo.importPackage(
            loadPackage(blueprintAsset),
            BuildChannel.production,
          ),
          0,
        );
        expect(await repo.itemsOfType('lesson', locale: 'en-US'), isEmpty);
      },
    );
  });

  group('demo package', () {
    final pkg = loadPackage(demoAsset);

    test('every item is labelled as unreviewed demonstration content', () {
      expect(pkg.items, isNotEmpty);
      for (final i in pkg.items) {
        expect(i.reviewStatus, ReviewStatus.demoUnreviewed, reason: i.id);
      }
    });

    test(
      'curricula list 18 athletic training and 29 physiotherapy subjects',
      () {
        final subjects = {
          for (final i in pkg.items.where((i) => i.type == 'subject'))
            i.payload['subjectId']: i,
        };
        for (final (id, count) in [
          ('curriculum.athletic_training', 18),
          ('curriculum.physiotherapy', 29),
        ]) {
          final ids =
              pkg.items.firstWhere((i) => i.id == id).payload['subjectIds']
                  as List;
          expect(ids, hasLength(count));
          expect(ids.toSet(), hasLength(count), reason: 'duplicates in $id');
          expect(ids.every(subjects.containsKey), isTrue);
        }
      },
    );

    test('lessons parse and every exercise has a valid answer key', () {
      final lessons = pkg.items
          .where((i) => i.type == 'lesson')
          .map(Lesson.fromContent);
      expect(lessons, isNotEmpty);
      for (final l in lessons) {
        final objectiveIds = l.objectives.map((o) => o.id).toSet();
        for (final e in l.exercises.whereType<ChoiceExercise>()) {
          final optionIds = e.options.map((o) => o.id).toSet();
          expect(e.correctOptionIds, isNotEmpty, reason: e.id);
          expect(
            optionIds.containsAll(e.correctOptionIds),
            isTrue,
            reason: e.id,
          );
          expect(
            optionIds.containsAll(e.misconceptions.keys),
            isTrue,
            reason: e.id,
          );
          expect(
            e.misconceptions.keys.any(e.correctOptionIds.contains),
            isFalse,
            reason: '${e.id}: misconception attached to a correct option',
          );
          expect(
            objectiveIds.containsAll(e.objectiveIds),
            isTrue,
            reason: e.id,
          );
          if (!e.multiSelect) {
            expect(e.correctOptionIds, hasLength(1), reason: e.id);
          }
        }
      }
    });

    test(
      'recall and blank rubrics accept their answers and reject distractors',
      () {
        final rubrics = [
          for (final i in pkg.items.where((i) => i.type == 'lesson'))
            for (final e in Lesson.fromContent(i).exercises)
              if (e is RecallExercise)
                (Lesson.fromContent(i), e, e.rubric)
              else if (e is ClozeExercise)
                for (final r in e.blanks.values) (Lesson.fromContent(i), e, r),
        ];
        expect(
          rubrics.whereType<(Lesson, ClozeExercise, AnswerRubric)>(),
          isNotEmpty,
        );
        for (final (lesson, e, r) in rubrics) {
          final objectiveIds = lesson.objectives.map((o) => o.id).toSet();
          expect(
            objectiveIds.containsAll(e.objectiveIds),
            isTrue,
            reason: e.id,
          );
          expect(r.components, isNotEmpty, reason: e.id);

          // Every accepted form earns the part it belongs to.
          for (final c in r.components) {
            expect(c.accepted, isNotEmpty, reason: '${e.id}/${c.id}');
            for (final form in [c.display, ...c.accepted]) {
              final g = RecallGrader.grade(r, form);
              final part = g.components.firstWhere(
                (x) => x.component.id == c.id,
              );
              expect(part.credited, isTrue, reason: '${e.id}: "$form"');
            }
          }
          // The full answer is fully correct.
          final full = r.components.map((c) => c.display).join(', ');
          expect(
            RecallGrader.grade(r, full).outcome,
            AnswerOutcome.correct,
            reason: '${e.id}: "$full"',
          );
          // No distractor earns anything, and none collides with an accepted form.
          final accepted = {
            for (final c in r.components)
              for (final a in c.accepted) RecallGrader.normalize(a),
          };
          for (final d in r.distractors) {
            expect(d.feedback, isNotEmpty, reason: e.id);
            for (final form in d.forms) {
              expect(
                accepted.contains(RecallGrader.normalize(form)),
                isFalse,
                reason: '${e.id}: "$form" is both right and wrong',
              );
              final g = RecallGrader.grade(r, form);
              expect(g.score, 0, reason: '${e.id}: distractor "$form"');
              expect(g.distractorsHit, isNotEmpty, reason: '${e.id}: "$form"');
            }
          }
        }
      },
    );

    test('the case introduction does not carry a diagnosis or findings', () {
      final c = pkg.items.firstWhere((i) => i.type == 'clinicalCaseIntro');
      const forbidden = ['diagnosis', 'findings', 'impression', 'answer'];
      for (final key in c.payload.keys) {
        expect(forbidden.any(key.toLowerCase().contains), isFalse, reason: key);
      }
    });
  });

  test('structured exercises are well formed and solvable', () {
    final pkg = loadPackage(demoAsset);
    final all = [
      for (final i in pkg.items.where((i) => i.type == 'lesson'))
        for (final e in Lesson.fromContent(i).exercises) e,
    ];
    final matching = all.whereType<MatchingExercise>().toList();
    final sequences = all.whereType<SequenceExercise>().toList();
    final clozes = all.whereType<ClozeExercise>().toList();
    expect(matching, isNotEmpty);
    expect(sequences, isNotEmpty);
    expect(clozes, isNotEmpty);

    for (final e in matching) {
      final pairIds = e.pairs.map((p) => p.id).toSet();
      final answerIds = e.answers.map((a) => a.id).toSet();
      expect(e.pairs.length, greaterThanOrEqualTo(2), reason: e.id);
      expect(pairIds, hasLength(e.pairs.length), reason: e.id);
      expect(answerIds, hasLength(e.pairs.length + e.extraAnswers.length));
      expect(
        e.answers.map((a) => a.text).toSet(),
        hasLength(answerIds.length),
        reason: '${e.id}: duplicate answer text',
      );
      for (final (pair, answer) in e.misconceptions.keys) {
        expect(pairIds, contains(pair), reason: e.id);
        expect(answerIds, contains(answer), reason: e.id);
        expect(
          pair,
          isNot(answer),
          reason: '${e.id}: feedback on a right pair',
        );
      }
      expect(e.grade({for (final p in e.pairs) p.id: p.id}).score, 1);
    }

    for (final e in sequences) {
      final ids = e.items.map((o) => o.id).toList();
      expect(ids.length, greaterThanOrEqualTo(3), reason: e.id);
      expect(ids.toSet(), hasLength(ids.length), reason: e.id);
      expect(e.grade(ids).score, 1, reason: e.id);
      expect(
        e.grade([for (final o in e.initialOrder) o.id]).score,
        lessThan(1),
        reason: '${e.id}: starts solved',
      );
    }

    for (final e in clozes) {
      expect(e.blankOrder.toSet(), e.blanks.keys.toSet(), reason: e.id);
      expect(e.blankOrder, hasLength(e.blanks.length), reason: e.id);
      final full = {
        for (final MapEntry(:key, :value) in e.blanks.entries)
          key: value.components.single.display,
      };
      expect(e.grade(full).score, 1, reason: e.id);
    }
  });

  test('choice grading is all-or-nothing', () {
    const e = ChoiceExercise(
      id: 'x',
      prompt: '',
      explanation: '',
      clinicalApplication: null,
      objectiveIds: [],
      multiSelect: true,
      options: [
        ChoiceOption('a', ''),
        ChoiceOption('b', ''),
        ChoiceOption('c', ''),
      ],
      correctOptionIds: {'a', 'b'},
      misconceptions: {},
    );
    expect(e.isCorrect({'a', 'b'}), isTrue);
    expect(e.isCorrect({'a'}), isFalse);
    expect(e.isCorrect({'a', 'b', 'c'}), isFalse);
  });

  test('BOC blueprint has five domains and a 100-question baseline', () {
    final b = loadPackage(blueprintAsset).items
        .map(ExamBlueprint.fromContent)
        .firstWhere((b) => b.profession == Profession.athleticTraining);
    expect(b.domains, hasLength(5));
    expect(b.baseline!.questionCount, 100);
    expect(b.baseline!.perDomain * b.domains.length, b.baseline!.questionCount);
    expect(b.verified, isFalse);
  });

  test('locale fallback prefers the requested locale', () async {
    final repo = InMemoryContentRepository();
    ContentItem item(String locale, String title) => ContentItem(
      id: 'lesson.x',
      type: 'lesson',
      version: 1,
      locale: locale,
      reviewStatus: ReviewStatus.published,
      payload: {'title': title},
    );
    await repo.importPackage(
      ContentPackage(
        id: 'p',
        version: 1,
        channel: 'test',
        items: [item('en-US', 'English'), item('de-DE', 'Deutsch')],
      ),
      BuildChannel.production,
    );
    expect(
      (await repo.item('lesson.x', locale: 'de-DE'))!.payload['title'],
      'Deutsch',
    );
    expect(
      (await repo.item('lesson.x', locale: 'ja-JP'))!.payload['title'],
      'English',
    );
    expect(await repo.itemsOfType('lesson', locale: 'de-DE'), hasLength(1));
  });
}
