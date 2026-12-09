import '../../content/domain/content.dart';

class ExamOption {
  const ExamOption(this.id, this.text);

  final String id;
  final String text;
}

/// One single-best-answer question in an exam bank (spec §20). Tags drive
/// the analytics: domain and subject always, region and clinical skill when
/// the question has them.
class ExamQuestion {
  const ExamQuestion({
    required this.id,
    required this.version,
    required this.blueprintId,
    required this.domainId,
    required this.subjectId,
    required this.stem,
    required this.options,
    required this.answer,
    required this.explanation,
    this.hint,
    this.objectiveIds = const [],
    this.region,
    this.skill,
    this.references = const [],
    this.testletId,
    this.isDemo = false,
  });

  factory ExamQuestion.fromContent(ContentItem item) {
    final p = item.payload;
    final q = ExamQuestion(
      id: item.id,
      version: item.version,
      blueprintId: p['blueprintId'] as String,
      domainId: p['domainId'] as String,
      subjectId: p['subjectId'] as String,
      stem: p['stem'] as String,
      options: [
        for (final o in p['options'] as List)
          ExamOption(o['id'] as String, o['text'] as String),
      ],
      answer: p['answer'] as String,
      explanation: p['explanation'] as String,
      hint: p['hint'] as String?,
      objectiveIds: [...?(p['objectiveIds'] as List?)?.cast<String>()],
      region: p['region'] as String?,
      skill: p['skill'] as String?,
      references: [...?(p['references'] as List?)?.cast<String>()],
      testletId: p['testletId'] as String?,
      isDemo: item.isDemo,
    );
    if (q.optionById(q.answer) == null) {
      throw FormatException('${item.id}: answer is not an option');
    }
    return q;
  }

  final String id;
  final int version;
  final String blueprintId;
  final String domainId;
  final String subjectId;
  final String stem;
  final List<ExamOption> options;
  final String answer;
  final String explanation;
  final String? hint;
  final List<String> objectiveIds;
  final String? region;
  final String? skill;

  /// Citations supplied by reviewers. Never generated.
  final List<String> references;

  /// The clinical testlet this question belongs to, if any.
  final String? testletId;
  final bool isDemo;

  ExamOption? optionById(String id) =>
      options.where((o) => o.id == id).firstOrNull;
}

/// A clinical testlet: one scenario shared by several questions that are
/// always asked together and in order (spec §20.2). The testlet's domain
/// decides where it counts when an exam is assembled; each question keeps
/// its own domain for scoring.
class ExamTestlet {
  const ExamTestlet({
    required this.id,
    required this.blueprintId,
    required this.domainId,
    required this.title,
    required this.scenario,
    required this.questionIds,
    this.isDemo = false,
  });

  factory ExamTestlet.fromContent(ContentItem item) {
    final p = item.payload;
    return ExamTestlet(
      id: item.id,
      blueprintId: p['blueprintId'] as String,
      domainId: p['domainId'] as String,
      title: p['title'] as String,
      scenario: p['scenario'] as String,
      questionIds: (p['questionIds'] as List).cast<String>(),
      isDemo: item.isDemo,
    );
  }

  final String id;
  final String blueprintId;
  final String domainId;
  final String title;
  final String scenario;

  /// In the order they are asked.
  final List<String> questionIds;
  final bool isDemo;
}
