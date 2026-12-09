import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/clock.dart';
import '../domain/content.dart';

/// Read access to installed educational content, with locale fallback to
/// [ContentLocale.fallback].
abstract interface class ContentRepository {
  /// Installs [package] if it is newer than the installed copy. Items the
  /// [channel] may not ship are skipped. Returns the number installed.
  Future<int> importPackage(ContentPackage package, BuildChannel channel);

  Future<List<ContentItem>> itemsOfType(String type, {required String locale});

  Future<ContentItem?> item(String id, {required String locale});

  /// Installed packages, by id.
  Future<List<InstalledPackage>> installedPackages();
}

class InstalledPackage {
  const InstalledPackage({
    required this.id,
    required this.version,
    required this.channel,
    required this.itemCount,
  });

  final String id;
  final int version;
  final String channel;
  final int itemCount;
}

class SqfliteContentRepository implements ContentRepository {
  SqfliteContentRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  @override
  Future<List<InstalledPackage>> installedPackages() async {
    final rows = await _db.db.rawQuery('''
      SELECT p.id, p.version, p.channel, COUNT(i.id) AS items
      FROM content_package p
      LEFT JOIN content_item i ON i.package_id = p.id
      GROUP BY p.id ORDER BY p.id
    ''');
    return [
      for (final r in rows)
        InstalledPackage(
          id: r['id']! as String,
          version: r['version']! as int,
          channel: r['channel']! as String,
          itemCount: r['items']! as int,
        ),
    ];
  }

  @override
  Future<int> importPackage(ContentPackage package, BuildChannel channel) {
    return _db.db.transaction((txn) async {
      final existing = await txn.query(
        'content_package',
        where: 'id = ?',
        whereArgs: [package.id],
      );
      if (existing.isNotEmpty &&
          (existing.first['version'] as int) >= package.version) {
        return 0;
      }
      await txn.delete(
        'content_item',
        where: 'package_id = ?',
        whereArgs: [package.id],
      );
      var count = 0;
      for (final item in package.items) {
        if (!ContentReleasePolicy.allows(item.reviewStatus, channel)) continue;
        await txn.insert('content_item', {
          'id': item.id,
          'locale': item.locale,
          'type': item.type,
          'version': item.version,
          'review_status': item.reviewStatus.wire,
          'package_id': package.id,
          'payload': jsonEncode(item.payload),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        count++;
      }
      await txn.insert('content_package', {
        'id': package.id,
        'version': package.version,
        'channel': package.channel,
        'installed_at': _clock().toUtc().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      return count;
    });
  }

  @override
  Future<List<ContentItem>> itemsOfType(
    String type, {
    required String locale,
  }) async {
    final rows = await _db.db.query(
      'content_item',
      where: 'type = ? AND locale IN (?, ?)',
      whereArgs: [type, locale, ContentLocale.fallback],
    );
    return _preferLocale(rows.map(_fromRow), locale);
  }

  @override
  Future<ContentItem?> item(String id, {required String locale}) async {
    final rows = await _db.db.query(
      'content_item',
      where: 'id = ? AND locale IN (?, ?)',
      whereArgs: [id, locale, ContentLocale.fallback],
    );
    final items = _preferLocale(rows.map(_fromRow), locale);
    return items.isEmpty ? null : items.first;
  }

  static ContentItem _fromRow(Map<String, Object?> r) => ContentItem(
    id: r['id']! as String,
    type: r['type']! as String,
    version: r['version']! as int,
    locale: r['locale']! as String,
    reviewStatus: ReviewStatus.parse(r['review_status']! as String),
    payload: (jsonDecode(r['payload']! as String) as Map)
        .cast<String, dynamic>(),
  );
}

/// Keeps one item per id, preferring [locale] over the fallback, in the
/// original order.
List<ContentItem> _preferLocale(Iterable<ContentItem> items, String locale) {
  final byId = <String, ContentItem>{};
  for (final i in items) {
    final current = byId[i.id];
    if (current == null || i.locale == locale) byId[i.id] = i;
  }
  return byId.values.toList();
}

/// In-memory implementation for widget tests and previews.
class InMemoryContentRepository implements ContentRepository {
  final _items = <String, ContentItem>{};
  final _packages = <String, int>{};
  final _installed = <String, InstalledPackage>{};

  @override
  Future<List<InstalledPackage>> installedPackages() async =>
      _installed.values.toList()..sort((a, b) => a.id.compareTo(b.id));

  @override
  Future<int> importPackage(
    ContentPackage package,
    BuildChannel channel,
  ) async {
    if ((_packages[package.id] ?? -1) >= package.version) return 0;
    var count = 0;
    for (final item in package.items) {
      if (!ContentReleasePolicy.allows(item.reviewStatus, channel)) continue;
      _items['${item.id}|${item.locale}'] = item;
      count++;
    }
    _packages[package.id] = package.version;
    _installed[package.id] = InstalledPackage(
      id: package.id,
      version: package.version,
      channel: package.channel,
      itemCount: count,
    );
    return count;
  }

  @override
  Future<List<ContentItem>> itemsOfType(
    String type, {
    required String locale,
  }) async => _preferLocale(
    _items.values.where(
      (i) =>
          i.type == type &&
          (i.locale == locale || i.locale == ContentLocale.fallback),
    ),
    locale,
  );

  @override
  Future<ContentItem?> item(String id, {required String locale}) async =>
      _items['$id|$locale'] ?? _items['$id|${ContentLocale.fallback}'];
}

final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => SqfliteContentRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);
