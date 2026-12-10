/// Seed catalogue categories: names only (Arabic + English),
/// no invented products, prices or ratings. The admin seed
/// action writes these to the Firestore `categories`
/// collection; real products are added by the owner.
///
/// Pure data + idempotency logic, unit-tested without
/// Firebase.
class SeedCategory {
  const SeedCategory({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.sortOrder,
  });

  /// Stable document id; seeding twice never duplicates.
  final String id;
  final String nameAr;
  final String nameEn;
  final int sortOrder;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameAr': nameAr,
        'nameEn': nameEn,
        'sortOrder': sortOrder,
        'isActive': true,
      };
}

const List<SeedCategory> seedCategories = [
  SeedCategory(
    id: 'citrus',
    nameAr: 'موالح',
    nameEn: 'Citrus',
    sortOrder: 1,
  ),
  SeedCategory(
    id: 'berries',
    nameAr: 'توت',
    nameEn: 'Berries',
    sortOrder: 2,
  ),
  SeedCategory(
    id: 'stone-fruit',
    nameAr: 'فواكه ذات نواة',
    nameEn: 'Stone Fruit',
    sortOrder: 3,
  ),
  SeedCategory(
    id: 'tropical',
    nameAr: 'فواكه استوائية',
    nameEn: 'Tropical',
    sortOrder: 4,
  ),
  SeedCategory(
    id: 'melons',
    nameAr: 'بطيخ وشمام',
    nameEn: 'Melons',
    sortOrder: 5,
  ),
  SeedCategory(
    id: 'grapes',
    nameAr: 'عنب',
    nameEn: 'Grapes',
    sortOrder: 6,
  ),
  SeedCategory(
    id: 'apples-pears',
    nameAr: 'تفاح وكمثرى',
    nameEn: 'Apples & Pears',
    sortOrder: 7,
  ),
  SeedCategory(
    id: 'dried-fruit',
    nameAr: 'فواكه مجففة',
    nameEn: 'Dried Fruit',
    sortOrder: 8,
  ),
];

/// The seed categories not yet present in [existingIds].
/// Running the seed again after a full seed returns empty —
/// that is the idempotency guarantee the admin button relies
/// on. Unknown existing categories are never touched.
List<SeedCategory> missingSeedCategories(Set<String> existingIds) {
  return seedCategories
      .where((category) => !existingIds.contains(category.id))
      .toList();
}
