import '../../content/domain/content.dart';
import '../../learn/domain/curriculum.dart';

/// Configurable examination blueprint (spec §20, §21). Blueprints are
/// content, so exam structure changes ship as content updates.
class ExamBlueprint {
  const ExamBlueprint({
    required this.id,
    required this.profession,
    required this.name,
    required this.shortName,
    required this.verified,
    required this.domains,
    required this.baseline,
    required this.formats,
    this.practiceSecondsPerQuestion,
    this.tagLabels = const {},
  });

  factory ExamBlueprint.fromContent(ContentItem item) {
    final p = item.payload;
    final b = p['baseline'] as Map?;
    return ExamBlueprint(
      id: item.id,
      profession: Profession.parse(p['profession'] as String),
      name: p['name'] as String,
      shortName: p['shortName'] as String,
      verified: p['verification'] == 'verified',
      domains: [
        for (final d in p['domains'] as List)
          ExamDomain(
            id: d['id'] as String,
            number: d['number'] as int,
            title: d['title'] as String,
            weight: (d['weight'] as num?)?.toDouble(),
          ),
      ],
      baseline: b == null
          ? null
          : BaselineConfig(
              questionCount: b['questionCount'] as int,
              perDomain: b['perDomain'] as int,
            ),
      formats: [
        for (final f in p['formats'] as List)
          ExamFormat(
            id: f['id'] as String,
            questionCount: f['questionCount'] as int,
            singleDomain: f['singleDomain'] as bool? ?? false,
            timeLimitMinutes: f['timeLimitMinutes'] as int?,
            custom: f['custom'] as bool? ?? false,
            testletsOnly: f['testletsOnly'] as bool? ?? false,
          ),
      ],
      practiceSecondsPerQuestion: p['practiceSecondsPerQuestion'] as int?,
      tagLabels: {
        for (final e in ((p['tagLabels'] as Map?) ?? const {}).entries)
          e.key as String: (e.value as Map).cast<String, String>(),
      },
    );
  }

  final String id;
  final Profession profession;
  final String name;
  final String shortName;

  /// False until terminology, weights and timing are checked against the
  /// official specification.
  final bool verified;
  final List<ExamDomain> domains;
  final BaselineConfig? baseline;
  final List<ExamFormat> formats;

  /// Time allowed per question in timed practice. Draft, not official
  /// timing; null means timed practice is unavailable.
  final int? practiceSecondsPerQuestion;

  /// Display names for question tags, by tag kind (`region`, `skill`).
  final Map<String, Map<String, String>> tagLabels;

  ExamFormat? format(String id) => formats.where((f) => f.id == id).firstOrNull;

  ExamDomain? domain(String id) => domains.where((d) => d.id == id).firstOrNull;
}

class ExamDomain {
  const ExamDomain({
    required this.id,
    required this.number,
    required this.title,
    this.weight,
  });

  final String id;
  final int number;
  final String title;
  final double? weight;
}

class BaselineConfig {
  const BaselineConfig({required this.questionCount, required this.perDomain});
  final int questionCount;
  final int perDomain;
}

class ExamFormat {
  const ExamFormat({
    required this.id,
    required this.questionCount,
    this.singleDomain = false,
    this.timeLimitMinutes,
    this.custom = false,
    this.testletsOnly = false,
  });

  final String id;
  final int questionCount;
  final bool singleDomain;
  final int? timeLimitMinutes;

  /// The learner chooses the count and domains.
  final bool custom;

  /// Only clinical testlets.
  final bool testletsOnly;
}
