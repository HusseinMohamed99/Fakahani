/// Admin-controlled promo banner (Stage 4), stored in the
/// Firestore `banners` collection. Pure model + visibility
/// logic, no Flutter/Firebase, so the active-window and
/// ordering rules are unit-testable.
///
/// Document fields: `id`, `titleAr`, `titleEn`, `imageUrl`,
/// `targetType` (`category` | `product` | `deals`),
/// `targetId` (category id or product code; empty for deals),
/// `isActive`, `sortOrder`, optional `startAt` / `endAt`
/// (ISO-8601 strings; Firestore timestamps set from the
/// console are also parsed).
enum BannerTargetType {
  category,
  product,
  deals;

  static BannerTargetType parse(Object? value) =>
      switch (value?.toString().trim().toLowerCase()) {
        'category' => BannerTargetType.category,
        'product' => BannerTargetType.product,
        _ => BannerTargetType.deals,
      };
}

class PromoBanner {
  const PromoBanner({
    required this.id,
    this.titleAr = '',
    this.titleEn = '',
    this.imageUrl = '',
    this.targetType = BannerTargetType.deals,
    this.targetId = '',
    this.isActive = true,
    this.sortOrder = 0,
    this.startAt,
    this.endAt,
  });

  factory PromoBanner.fromJson(
    Map<String, dynamic> json, {
    String? documentId,
  }) {
    return PromoBanner(
      id:
          (json['id']?.toString().trim().isNotEmpty == true
                  ? json['id'].toString().trim()
                  : (documentId ?? ''))
              .trim(),
      titleAr: json['titleAr']?.toString().trim() ?? '',
      titleEn: json['titleEn']?.toString().trim() ?? '',
      imageUrl: json['imageUrl']?.toString().trim() ?? '',
      targetType: BannerTargetType.parse(json['targetType']),
      targetId: json['targetId']?.toString().trim() ?? '',
      isActive: json['isActive'] != false,
      sortOrder: parseBannerInt(json['sortOrder']),
      startAt: parseBannerDate(json['startAt']),
      endAt: parseBannerDate(json['endAt']),
    );
  }

  final String id;
  final String titleAr;
  final String titleEn;
  final String imageUrl;
  final BannerTargetType targetType;

  /// Category id or product code, per [targetType].
  final String targetId;
  final bool isActive;
  final int sortOrder;
  final DateTime? startAt;
  final DateTime? endAt;

  String titleFor({required bool isArabic}) {
    final primary = isArabic ? titleAr : titleEn;
    if (primary.isNotEmpty) return primary;
    return isArabic ? titleEn : titleAr;
  }

  bool get hasTitle => titleAr.isNotEmpty || titleEn.isNotEmpty;

  /// Visible on the storefront at [now]: switched on and
  /// inside the optional window. [startAt] is inclusive;
  /// [endAt] is inclusive too (the admin form stores a
  /// date-only end as 23:59:59 of that day).
  bool isVisibleAt(DateTime now) {
    if (!isActive || !hasTitle) return false;
    final start = startAt;
    if (start != null && now.isBefore(start)) return false;
    final end = endAt;
    if (end != null && now.isAfter(end)) return false;
    return true;
  }

  PromoBanner copyWith({bool? isActive}) {
    return PromoBanner(
      id: id,
      titleAr: titleAr,
      titleEn: titleEn,
      imageUrl: imageUrl,
      targetType: targetType,
      targetId: targetId,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder,
      startAt: startAt,
      endAt: endAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'titleAr': titleAr,
    'titleEn': titleEn,
    'imageUrl': imageUrl,
    'targetType': targetType.name,
    'targetId': targetType == BannerTargetType.deals ? '' : targetId,
    'isActive': isActive,
    'sortOrder': sortOrder,
    if (startAt != null) 'startAt': startAt!.toIso8601String(),
    if (endAt != null) 'endAt': endAt!.toIso8601String(),
  };
}

/// The banners the home carousel may show at [now], in admin
/// order ([PromoBanner.sortOrder], then title for stability).
/// Inactive, not-yet-started and expired banners never show;
/// when this is empty the home screen falls back to the
/// existing featured-offers banner.
List<PromoBanner> visibleBanners(List<PromoBanner> banners, DateTime now) {
  final visible = banners.where((banner) => banner.isVisibleAt(now)).toList()
    ..sort((a, b) {
      final byOrder = a.sortOrder.compareTo(b.sortOrder);
      if (byOrder != 0) return byOrder;
      return a.titleFor(isArabic: false).compareTo(b.titleFor(isArabic: false));
    });
  return visible;
}

/// All banners in admin order (including inactive ones, which
/// only the admin list shows).
List<PromoBanner> sortedBanners(List<PromoBanner> banners) {
  return [...banners]..sort((a, b) {
    final byOrder = a.sortOrder.compareTo(b.sortOrder);
    if (byOrder != 0) return byOrder;
    return a.id.compareTo(b.id);
  });
}

int parseBannerInt(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString().trim() ?? '') ?? 0;
}

/// Accepts ISO strings, epoch millis and Firestore Timestamp
/// objects (duck-typed via `toDate`) so banners created in
/// the Firebase console parse the same as app-created ones.
DateTime? parseBannerDate(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is num) {
    return DateTime.fromMillisecondsSinceEpoch(value.toInt());
  }
  final text = value.toString().trim();
  final parsed = DateTime.tryParse(text);
  if (parsed != null) return parsed;
  try {
    final dynamic result = (value as dynamic).toDate();
    if (result is DateTime) return result;
  } catch (_) {
    // Not a Timestamp-like value.
  }
  return null;
}
