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
          ),
      ],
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
  });

  final String id;
  final int questionCount;
  final bool singleDomain;
  final int? timeLimitMinutes;
}
