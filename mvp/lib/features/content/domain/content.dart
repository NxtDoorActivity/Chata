/// Editorial workflow states (spec §29) plus a state for development
/// demonstration content, which must never reach production.
enum ReviewStatus {
  draft('draft'),
  underReview('under_review'),
  changesRequested('changes_requested'),
  approved('approved'),
  published('published'),
  archived('archived'),
  demoUnreviewed('demo_unreviewed');

  const ReviewStatus(this.wire);
  final String wire;

  static ReviewStatus parse(String value) => ReviewStatus.values.firstWhere(
    (s) => s.wire == value,
    orElse: () => throw FormatException('Unknown review status: $value'),
  );
}

/// Which content a build may install. Selected at compile time with
/// `--dart-define=MVP_BUILD_CHANNEL=production|internal|development`.
enum BuildChannel {
  development,
  internal,
  production;

  static BuildChannel get current {
    const value = String.fromEnvironment(
      'MVP_BUILD_CHANNEL',
      defaultValue: 'development',
    );
    return BuildChannel.values.firstWhere(
      (c) => c.name == value,
      orElse: () => BuildChannel.production,
    );
  }
}

/// The safeguard from spec §29: production builds install only published
/// content. Demonstration and draft content are rejected at import time.
abstract final class ContentReleasePolicy {
  static bool allows(ReviewStatus status, BuildChannel channel) =>
      switch (channel) {
        BuildChannel.production => status == ReviewStatus.published,
        BuildChannel.internal => status != ReviewStatus.archived,
        BuildChannel.development => status != ReviewStatus.archived,
      };
}

class ContentItem {
  const ContentItem({
    required this.id,
    required this.type,
    required this.version,
    required this.locale,
    required this.reviewStatus,
    required this.payload,
  });

  factory ContentItem.fromJson(Map<String, dynamic> json) => ContentItem(
    id: json['id'] as String,
    type: json['type'] as String,
    version: json['version'] as int,
    locale: json['locale'] as String,
    reviewStatus: ReviewStatus.parse(json['reviewStatus'] as String),
    payload: (json['payload'] as Map).cast<String, dynamic>(),
  );

  final String id;
  final String type;
  final int version;
  final String locale;
  final ReviewStatus reviewStatus;
  final Map<String, dynamic> payload;

  bool get isDemo => reviewStatus == ReviewStatus.demoUnreviewed;
}

class ContentPackage {
  const ContentPackage({
    required this.id,
    required this.version,
    required this.channel,
    required this.items,
  });

  factory ContentPackage.fromJson(Map<String, dynamic> json) => ContentPackage(
    id: json['packageId'] as String,
    version: json['version'] as int,
    channel: json['channel'] as String,
    items: [
      for (final i in json['items'] as List)
        ContentItem.fromJson((i as Map).cast<String, dynamic>()),
    ],
  );

  final String id;
  final int version;
  final String channel;
  final List<ContentItem> items;
}

abstract final class ContentLocale {
  static const fallback = 'en-US';
}
