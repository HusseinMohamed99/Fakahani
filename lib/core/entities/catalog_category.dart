import 'package:fakahani/core/entities/product_entity.dart';

class CatalogCategory {
  const CatalogCategory(this.id, this.nameAr, this.nameEn, this.sortOrder);
  final String id;
  final String nameAr;
  final String nameEn;
  final int sortOrder;

  String label(String language) => language == 'ar' ? nameAr : nameEn;

  static List<CatalogCategory> parse(List<dynamic> documents) {
    final result = <CatalogCategory>[];
    for (final doc in documents.whereType<Map>()) {
      if (doc['isActive'] == false) continue;
      final id = doc['id']?.toString().trim() ?? '';
      final ar = doc['nameAr']?.toString().trim() ?? '';
      final en = doc['nameEn']?.toString().trim() ?? '';
      if (id.isEmpty || (ar.isEmpty && en.isEmpty)) continue;
      result.add(
        CatalogCategory(
          id,
          ar.isEmpty ? en : ar,
          en.isEmpty ? ar : en,
          (doc['sortOrder'] as num?)?.toInt() ?? 0,
        ),
      );
    }
    return result..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }
}

List<ProductEntity> productsInCategory(
  List<ProductEntity> products,
  String? id,
) => id == null
    ? products
    : products.where((item) => item.categoryId == id).toList();
