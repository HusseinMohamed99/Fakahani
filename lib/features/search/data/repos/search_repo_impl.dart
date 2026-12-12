import 'package:fakahani/core/entities/catalog_category.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/logic/search_normalization/search_normalization.dart';
import 'package:fakahani/core/models/product_model.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/search/domain/repos/search_repo.dart';

class SearchRepoImpl implements SearchRepo {
  SearchRepoImpl(
    this.db, {
    this.collectionPath = 'products',
    this.categoriesPath = FirebaseEndpoints.categories,
  });
  final DatabaseServices db;
  final String collectionPath;
  final String categoriesPath;

  /// Category id -> Arabic/English names, so a category label
  /// passed from smart-search suggestions/popular searches
  /// (e.g. «موالح» or "Citrus") matches its products (SEARCH-01).
  /// Fail-soft: if categories cannot be read, search still works
  /// on product names/codes exactly as before.
  Future<Map<String, CatalogCategory>> _categoriesById() async {
    try {
      final dynamic data = await db.getData(path: categoriesPath, query: {});
      if (data is! List) return const {};
      return {
        for (final category in CatalogCategory.parse(data))
          category.id: category,
      };
    } catch (_) {
      return const {};
    }
  }

  /// Client-side over the catalogue: Firestore prefix search
  /// cannot do case-insensitive or Arabic-normalized matching
  /// (ة/ه, ي/ى, إ/ا, diacritics), and the fruit catalogue is
  /// small enough to filter locally. Matches name, Arabic
  /// name, English name, code and the product's category name
  /// (Arabic and English, cross-language); inactive products
  /// hide.
  @override
  Future<List<ProductEntity>> searchProducts(String query) async {
    final dynamic data = await db.getData(path: collectionPath, query: {});
    if (data is! List) return const [];
    final categoriesById = await _categoriesById();
    return data
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (e) => ProductModel.fromJson(Map<String, dynamic>.from(e)).toEntity(),
        )
        .where((product) => product.isActive)
        .where((product) {
          final category = categoriesById[product.categoryId];
          return anySearchFieldMatches([
            product.name,
            product.nameAr,
            product.nameEn,
            product.code,
            category?.nameAr,
            category?.nameEn,
          ], query);
        })
        .toList();
  }
}
