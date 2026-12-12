import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/search/data/repos/search_repo_impl.dart';
import 'package:flutter_test/flutter_test.dart';

/// SEARCH-01 regression: smart-search suggestions/popular pass
/// category labels («موالح») into search; those must return the
/// category's products, not an empty screen.
class _FakeDb implements DatabaseServices {
  _FakeDb(this.byPath);
  final Map<String, dynamic> byPath;

  @override
  Future<dynamic> getData({
    required String path,
    String? documentID,
    Map<String, dynamic>? query,
  }) async => byPath[path];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Map<String, dynamic> _product(
  String id,
  String nameAr,
  String nameEn,
  String categoryId,
) => {
  'id': id,
  'code': id,
  'name': nameAr,
  'nameAr': nameAr,
  'nameEn': nameEn,
  'categoryId': categoryId,
  'price': 35,
  'description': '',
  'isActive': true,
};

void main() {
  final repo = SearchRepoImpl(
    _FakeDb({
      'products': [
        _product('FAK-001', 'برتقال', 'Orange', 'citrus'),
        _product('FAK-002', 'يوسفي', 'Mandarin', 'citrus'),
        _product('FAK-003', 'ليمون', 'Lemon', 'citrus'),
        _product('FAK-004', 'فراولة', 'Strawberry', 'berries'),
      ],
      'categories': [
        {
          'id': 'citrus',
          'nameAr': 'موالح',
          'nameEn': 'Citrus',
          'sortOrder': 1,
          'isActive': true,
        },
        {
          'id': 'berries',
          'nameAr': 'توت',
          'nameEn': 'Berries',
          'sortOrder': 2,
          'isActive': true,
        },
      ],
    }),
  );

  test('Arabic category label returns its 3 products', () async {
    final results = await repo.searchProducts('موالح');
    expect(results.map((p) => p.id), ['FAK-001', 'FAK-002', 'FAK-003']);
  });

  test('English category label works cross-language', () async {
    final results = await repo.searchProducts('citrus');
    expect(results.length, 3);
    final berries = await repo.searchProducts('Berries');
    expect(berries.map((p) => p.id), ['FAK-004']);
  });

  test('product name search unchanged', () async {
    expect((await repo.searchProducts('برتقال')).single.id, 'FAK-001');
    expect((await repo.searchProducts('strawberry')).single.id, 'FAK-004');
    expect(await repo.searchProducts('بطيخ'), isEmpty);
  });
}
