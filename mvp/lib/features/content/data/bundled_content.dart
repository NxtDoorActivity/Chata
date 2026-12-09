import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/content.dart';
import 'content_repository.dart';

/// Content packages shipped inside the app bundle. Downloadable packages
/// (spec §25) will use the same format through the download manager.
const bundledPackageAssets = <String>[
  'assets/content/demo/demo_content_v1.json',
  'assets/content/config/exam_blueprints_v1.json',
  'assets/content/demo/boc_demo_questions_v1.json',
];

typedef PackageLoader = Future<List<ContentPackage>> Function();

final bundledPackagesProvider = Provider<PackageLoader>(
  (ref) =>
      () async => [
        for (final asset in bundledPackageAssets)
          ContentPackage.fromJson(
            jsonDecode(await rootBundle.loadString(asset))
                as Map<String, dynamic>,
          ),
      ],
);

Future<void> installPackages(
  ContentRepository repository,
  List<ContentPackage> packages, {
  BuildChannel? channel,
}) async {
  for (final package in packages) {
    await repository.importPackage(package, channel ?? BuildChannel.current);
  }
}
