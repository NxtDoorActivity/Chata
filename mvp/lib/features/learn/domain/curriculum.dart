import '../../content/domain/content.dart';
import 'exercise_grading.dart';
import 'recall_grading.dart';

enum Profession {
  athleticTraining('athletic_training'),
  physiotherapy('physiotherapy');

  const Profession(this.wire);
  final String wire;

  static Profession parse(String v) =>
      Profession.values.firstWhere((p) => p.wire == v);
}

/// Spec §14 progression.
enum LearningStage {
  learn,
  recognize,
  associate,
  recall,
  explain,
  apply,
  retain,
}

class Subject {
  const Subject({
    required this.id,
    required this.title,
    required this.regionOrganized,
    required this.professions,
    required this.isDemo,
  });

  factory Subject.fromContent(ContentItem item) {
    final p = item.payload;
    return Subject(
      id: p['subjectId'] as String,
      title: p['title'] as String,
      regionOrganized: p['regionOrganized'] as bool,
      professions: [
        for (final w in p['professions'] as List) Profession.parse(w as String),
      ],
      isDemo: item.isDemo,
    );
  }

  final String id;
  final String title;
  final bool regionOrganized;
  final List<Profession> professions;
  final bool isDemo;
}

class LearningObjective {
  const LearningObjective(this.id, this.text);
  final String id;
  final String text;
}

class ChoiceOption {
  const ChoiceOption(this.id, this.text);
  final String id;
  final String text;
}

/// Exercise formats implemented so far. Other formats from spec §14
/// (matching, drag and drop, hotspots, recall, ...) are added as subclasses.
sealed class Exercise {
  const Exercise({
    required this.id,
    required this.prompt,
    required this.explanation,
    required this.clinicalApplication,
    required this.objectiveIds,
  });

  factory Exercise.fromJson(Map<String, dynamic> j) {
    final kind = j['kind'] as String;
    return switch (kind) {
      'multipleChoice' || 'multipleSelect' => ChoiceExercise(
        id: j['id'] as String,
        prompt: j['prompt'] as String,
        multiSelect: kind == 'multipleSelect',
        options: [
          for (final o in j['options'] as List)
            ChoiceOption(o['id'] as String, o['text'] as String),
        ],
        correctOptionIds: {
          for (final c in j['correctOptionIds'] as List) c as String,
        },
        explanation: j['explanation'] as String,
        misconceptions: (j['misconceptions'] as Map? ?? const {})
            .cast<String, String>(),
        clinicalApplication: j['clinicalApplication'] as String?,
        objectiveIds: [for (final o in j['objectiveIds'] as List) o as String],
      ),
      'typedRecall' => RecallExercise(
        id: j['id'] as String,
        prompt: j['prompt'] as String,
        rubric: AnswerRubric.fromJson(
          (j['rubric'] as Map).cast<String, dynamic>(),
        ),
        explanation: j['explanation'] as String,
        clinicalApplication: j['clinicalApplication'] as String?,
        objectiveIds: [for (final o in j['objectiveIds'] as List) o as String],
      ),
      'matching' => MatchingExercise(
        id: j['id'] as String,
        prompt: j['prompt'] as String,
        pairs: [
          for (final p in j['pairs'] as List)
            MatchPair(
              p['id'] as String,
              p['prompt'] as String,
              p['answer'] as String,
            ),
        ],
        extraAnswers: [
          for (final o in j['extraAnswers'] as List? ?? const [])
            ChoiceOption(o['id'] as String, o['text'] as String),
        ],
        misconceptions: {
          for (final m in j['misconceptions'] as List? ?? const [])
            (m['pairId'] as String, m['answerId'] as String):
                m['text'] as String,
        },
        partialCredit: j['partialCredit'] as bool? ?? false,
        explanation: j['explanation'] as String,
        clinicalApplication: j['clinicalApplication'] as String?,
        objectiveIds: _ids(j['objectiveIds']),
      ),
      'sequence' => SequenceExercise(
        id: j['id'] as String,
        prompt: j['prompt'] as String,
        items: [
          for (final o in j['items'] as List)
            ChoiceOption(o['id'] as String, o['text'] as String),
        ],
        partialCredit: j['partialCredit'] as bool? ?? false,
        explanation: j['explanation'] as String,
        clinicalApplication: j['clinicalApplication'] as String?,
        objectiveIds: _ids(j['objectiveIds']),
      ),
      'cloze' => ClozeExercise(
        id: j['id'] as String,
        prompt: j['prompt'] as String,
        text: j['text'] as String,
        blanks: {
          for (final b in j['blanks'] as List)
            b['id'] as String: AnswerRubric(
              id: '${j['id']}.${b['id']}',
              components: [
                AnswerComponent(
                  id: b['id'] as String,
                  display: b['display'] as String,
                  accepted: _ids(b['accepted']),
                ),
              ],
              distractors: [
                for (final d in b['distractors'] as List? ?? const [])
                  Distractor.fromJson((d as Map).cast<String, dynamic>()),
              ],
              ignoreWords: _ids(b['ignoreWords'] ?? const []),
            ),
        },
        partialCredit: j['partialCredit'] as bool? ?? false,
        explanation: j['explanation'] as String,
        clinicalApplication: j['clinicalApplication'] as String?,
        objectiveIds: _ids(j['objectiveIds']),
      ),
      _ => throw FormatException('Unsupported exercise kind: $kind'),
    };
  }

  static List<String> _ids(Object? list) => [
    for (final o in list as List) o as String,
  ];

  final String id;
  final String prompt;
  final String explanation;
  final String? clinicalApplication;
  final List<String> objectiveIds;
}

class MatchPair {
  const MatchPair(this.id, this.prompt, this.answer);
  final String id;
  final String prompt;
  final String answer;
}

/// Match each prompt to one answer (spec §17 matching / drag and drop).
/// Answers are identified by their pair id; extra answers are distractors
/// that match nothing.
class MatchingExercise extends Exercise {
  const MatchingExercise({
    required super.id,
    required super.prompt,
    required super.explanation,
    required super.clinicalApplication,
    required super.objectiveIds,
    required this.pairs,
    required this.extraAnswers,
    required this.misconceptions,
    required this.partialCredit,
  });

  final List<MatchPair> pairs;
  final List<ChoiceOption> extraAnswers;

  /// Feedback for a specific wrong pairing, keyed by (pair id, answer id).
  final Map<(String, String), String> misconceptions;
  final bool partialCredit;

  /// Answer options in a stable shuffled order.
  List<ChoiceOption> get answers => stableShuffle([
    for (final p in pairs) ChoiceOption(p.id, p.answer),
    ...extraAnswers,
  ], id);

  /// [assignment] maps pair id to the chosen answer id.
  MatchGrade grade(Map<String, String> assignment) {
    final correct = {
      for (final p in pairs)
        if (assignment[p.id] == p.id) p.id,
    };
    final (score, outcome) = scoreOutcome(
      pairs.isEmpty ? 0 : correct.length / pairs.length,
      partial: partialCredit,
    );
    return MatchGrade(
      score: score,
      outcome: outcome,
      correctPairIds: correct,
      misconceptions: [
        for (final p in pairs)
          if (assignment[p.id] case final a? when a != p.id)
            ?misconceptions[(p.id, a)],
      ],
    );
  }
}

/// Put items in order (spec §17 sequencing). [items] are listed in the
/// correct order; learners start from a stable shuffle.
class SequenceExercise extends Exercise {
  const SequenceExercise({
    required super.id,
    required super.prompt,
    required super.explanation,
    required super.clinicalApplication,
    required super.objectiveIds,
    required this.items,
    required this.partialCredit,
  });

  final List<ChoiceOption> items;
  final bool partialCredit;

  List<ChoiceOption> get initialOrder => stableShuffle(items, id);

  /// Partial credit counts the items already in the right relative order
  /// (longest increasing run), so one misplaced item costs one item, not
  /// every position after it.
  SequenceGrade grade(List<String> order) {
    final rank = {for (var i = 0; i < items.length; i++) items[i].id: i};
    final ranks = [for (final id in order) rank[id] ?? -1];
    final inPlace = [for (var i = 0; i < ranks.length; i++) ranks[i] == i];
    final valid =
        order.length == items.length &&
        order.toSet().length == items.length &&
        !ranks.contains(-1);
    final raw = !valid || items.isEmpty
        ? 0.0
        : longestIncreasingRun(ranks) / items.length;
    final (score, outcome) = scoreOutcome(raw, partial: partialCredit);
    return SequenceGrade(score: score, outcome: outcome, inPlace: inPlace);
  }
}

/// Fill in the blanks by typing (spec §17). Placeholders `{{id}}` in [text]
/// name blanks; each blank is graded by its own one-part rubric, with the
/// same spelling tolerance and distractor rules as typed recall.
class ClozeExercise extends Exercise {
  const ClozeExercise({
    required super.id,
    required super.prompt,
    required super.explanation,
    required super.clinicalApplication,
    required super.objectiveIds,
    required this.text,
    required this.blanks,
    required this.partialCredit,
  });

  static final placeholder = RegExp(r'\{\{(\w+)\}\}');

  final String text;
  final Map<String, AnswerRubric> blanks;
  final bool partialCredit;

  /// Text and blank ids in reading order: each entry is either literal text
  /// or a blank id (`isBlank`).
  List<({String value, bool isBlank})> get segments {
    final out = <({String value, bool isBlank})>[];
    var at = 0;
    for (final m in placeholder.allMatches(text)) {
      if (m.start > at) {
        out.add((value: text.substring(at, m.start), isBlank: false));
      }
      out.add((value: m.group(1)!, isBlank: true));
      at = m.end;
    }
    if (at < text.length) out.add((value: text.substring(at), isBlank: false));
    return out;
  }

  /// Blank ids in reading order.
  List<String> get blankOrder => [
    for (final s in segments)
      if (s.isBlank) s.value,
  ];

  ClozeGrade grade(Map<String, String> answers) {
    final results = {
      for (final e in blanks.entries)
        e.key: RecallGrader.grade(e.value, answers[e.key] ?? ''),
    };
    final total = results.values.fold<double>(0, (a, g) => a + g.score);
    final (score, outcome) = scoreOutcome(
      blanks.isEmpty ? 0 : total / blanks.length,
      partial: partialCredit,
    );
    return ClozeGrade(score: score, outcome: outcome, blanks: results);
  }
}

/// Free recall without answer choices (spec §17). The same rubric grades
/// typed answers and, later, speech transcripts, with equal weight.
class RecallExercise extends Exercise {
  const RecallExercise({
    required super.id,
    required super.prompt,
    required super.explanation,
    required super.clinicalApplication,
    required super.objectiveIds,
    required this.rubric,
  });

  final AnswerRubric rubric;

  RecallGrade grade(String answer) => RecallGrader.grade(rubric, answer);
}

class ChoiceExercise extends Exercise {
  const ChoiceExercise({
    required super.id,
    required super.prompt,
    required super.explanation,
    required super.clinicalApplication,
    required super.objectiveIds,
    required this.multiSelect,
    required this.options,
    required this.correctOptionIds,
    required this.misconceptions,
  });

  final bool multiSelect;
  final List<ChoiceOption> options;
  final Set<String> correctOptionIds;

  /// Feedback for specific wrong options, keyed by option id.
  final Map<String, String> misconceptions;

  /// All-or-nothing grading. Partial credit for multi-select is a rubric
  /// decision for the content team (DECISIONS.md, open question Q-09).
  bool isCorrect(Set<String> selected) =>
      selected.length == correctOptionIds.length &&
      selected.containsAll(correctOptionIds);
}

class Lesson {
  const Lesson({
    required this.id,
    required this.subjectId,
    required this.unit,
    required this.chapter,
    required this.title,
    required this.estimatedMinutes,
    required this.stage,
    required this.introduction,
    required this.objectives,
    required this.exercises,
    required this.isDemo,
    this.region,
  });

  factory Lesson.fromContent(ContentItem item) {
    final p = item.payload;
    return Lesson(
      id: item.id,
      subjectId: p['subjectId'] as String,
      unit: p['unit'] as String,
      chapter: p['chapter'] as String,
      title: p['title'] as String,
      estimatedMinutes: p['estimatedMinutes'] as int,
      stage: LearningStage.values.byName(p['stage'] as String),
      introduction: p['introduction'] as String,
      region: p['region'] as String?,
      objectives: [
        for (final o in p['objectives'] as List)
          LearningObjective(o['id'] as String, o['text'] as String),
      ],
      exercises: [
        for (final e in p['exercises'] as List)
          Exercise.fromJson((e as Map).cast<String, dynamic>()),
      ],
      isDemo: item.isDemo,
    );
  }

  final String id;
  final String subjectId;
  final String unit;
  final String chapter;
  final String title;
  final int estimatedMinutes;
  final LearningStage stage;
  final String introduction;
  final String? region;
  final List<LearningObjective> objectives;
  final List<Exercise> exercises;
  final bool isDemo;
}

/// The patient-introduction part of a clinical case (spec §18.2). Hidden
/// findings are deliberately not part of this model.
class ClinicalCaseIntro {
  const ClinicalCaseIntro({
    required this.id,
    required this.title,
    required this.topic,
    required this.difficulty,
    required this.estimatedMinutes,
    required this.ageYears,
    required this.activity,
    required this.setting,
    required this.chiefComplaint,
    required this.introduction,
    required this.isDemo,
  });

  factory ClinicalCaseIntro.fromContent(ContentItem item) {
    final p = item.payload;
    final patient = (p['patient'] as Map).cast<String, dynamic>();
    return ClinicalCaseIntro(
      id: item.id,
      title: p['title'] as String,
      topic: p['topic'] as String,
      difficulty: p['difficulty'] as String,
      estimatedMinutes: p['estimatedMinutes'] as int,
      ageYears: patient['ageYears'] as int,
      activity: patient['activity'] as String,
      setting: patient['setting'] as String,
      chiefComplaint: p['chiefComplaint'] as String,
      introduction: p['introduction'] as String,
      isDemo: item.isDemo,
    );
  }

  final String id;
  final String title;
  final String topic;
  final String difficulty;
  final int estimatedMinutes;
  final int ageYears;
  final String activity;
  final String setting;
  final String chiefComplaint;
  final String introduction;
  final bool isDemo;
}
