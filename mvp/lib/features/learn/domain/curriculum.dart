import '../../content/domain/content.dart';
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
      _ => throw FormatException('Unsupported exercise kind: $kind'),
    };
  }

  final String id;
  final String prompt;
  final String explanation;
  final String? clinicalApplication;
  final List<String> objectiveIds;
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
