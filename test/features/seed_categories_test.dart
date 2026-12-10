import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/admin/data/admin_repo_impl.dart';
import 'package:fakahani/features/admin/domain/seed_categories.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDb implements DatabaseServices {
  final Map<String, Map<String, dynamic>> docs = {};

  @override
  Future<dynamic> getData({
    required String path,
    String? documentID,
    Map<String, dynamic>? query,
  }) async {
    if (documentID != null) return docs['$path/$documentID'];
    return docs.entries
        .where((e) => e.key.startsWith('$path/'))
        .map((e) => e.value)
        .toList();
  }

  @override
  Future<void> addData({
    required String path,
    required Map<String, dynamic> data,
    String? documentID,
  }) async {
    docs['$path/$documentID'] = data;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  group('seed categories data', () {
    test('names only, unique ids, ar/en complete', () {
      final ids = seedCategories.map((c) => c.id).toSet();
      expect(ids.length, seedCategories.length);
      for (final category in seedCategories) {
        expect(category.nameAr.trim(), isNotEmpty);
        expect(category.nameEn.trim(), isNotEmpty);
        final json = category.toJson();
        // No invented products/prices/ratings in the seed.
        expect(json.keys, isNot(contains('price')));
        expect(json.keys, isNot(contains('rating')));
      }
    });

    test('missing computation is idempotent', () {
      expect(missingSeedCategories(const {}).length,
          seedCategories.length);
      final all = seedCategories.map((c) => c.id).toSet();
      expect(missingSeedCategories(all), isEmpty);
      expect(
        missingSeedCategories({...all, 'unknown-custom'}),
        isEmpty,
      );
      final partial = missingSeedCategories({seedCategories.first.id});
      expect(partial.length, seedCategories.length - 1);
      expect(
        partial.any((c) => c.id == seedCategories.first.id),
        isFalse,
      );
    });
  });

  group('admin seed action', () {
    test('first seed adds all, second adds none', () async {
      final db = _FakeDb();
      final repo = AdminRepoImpl(db);
      final first = await repo.seedCategories();
      expect(first.getOrElse(() => -1), seedCategories.length);
      expect(db.docs.length, seedCategories.length);
      final second = await repo.seedCategories();
      expect(second.getOrElse(() => -1), 0);
      expect(db.docs.length, seedCategories.length);
    });

    test('existing custom categories are untouched', () async {
      final db = _FakeDb()
        ..docs['categories/custom'] = {
          'id': 'custom',
          'nameAr': 'خاص',
          'nameEn': 'Custom',
        }
        ..docs['categories/citrus'] = {
          'id': 'citrus',
          'nameAr': 'موالح معدّلة',
          'nameEn': 'Citrus edited',
        };
      final repo = AdminRepoImpl(db);
      final result = await repo.seedCategories();
      expect(
        result.getOrElse(() => -1),
        seedCategories.length - 1,
      );
      expect(db.docs['categories/custom']!['nameEn'], 'Custom');
      // The owner's edited citrus is not overwritten.
      expect(db.docs['categories/citrus']!['nameEn'], 'Citrus edited');
    });
  });
}
