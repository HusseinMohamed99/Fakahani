import 'package:equatable/equatable.dart';
import 'package:fakahani/core/entities/product_options.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/models/product_model.dart';

class ProductEntity extends Equatable {
  factory ProductEntity.fromMap(Map<String, dynamic> map) {
    final unit = ProductUnit.parse(map['unit']);
    final unitPrice = parseOptionalNum(map['unitPrice']);
    return ProductEntity(
      name: map['name']?.toString() ?? '',
      id: map['id']?.toString() ?? '',
      code: map['code']?.toString() ?? '',
      price: (map['price'] as num?) ?? 0,
      description: map['description']?.toString() ?? '',
      imageURL: map['imageURL']?.toString(),
      isFeaturedItem: map['isFeaturedItem'] == true,
      expiryMonth: (map['expiryMonth'] as num?)?.toInt() ?? 0,
      numberOfCalories: (map['numberOfCalories'] as num?)?.toInt() ?? 0,
      uintAmount: (map['uintAmount'] as num?)?.toInt() ?? 1,
      isOrganic: map['isOrganic'] == true,
      avgRating: (map['avgRating'] as num?) ?? 0,
      ratingCount: (map['ratingCount'] as num?)?.toInt() ?? 0,
      reviews: (map['reviews'] as List<dynamic>? ?? [])
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => ReviewEntity.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      // isFavorite is per-user state (users/{uid}/favorites),
      // overlaid by the repo; a legacy global flag on the
      // product document is never read.
      isFavorite: false,
      harvestDate: parseOptionalDate(map['harvestDate']),
      originAr: parseOptionalString(map['originAr'] ?? map['governorateAr']),
      originEn: parseOptionalString(map['originEn'] ?? map['governorateEn']),
      origin: parseOptionalString(map['origin'] ?? map['governorate']),
      ripenessTipAr: parseOptionalString(map['ripenessTipAr']),
      ripenessTipEn: parseOptionalString(map['ripenessTipEn']),
      ripenessTip: parseOptionalString(map['ripenessTip']),
      storageTipAr: parseOptionalString(map['storageTipAr']),
      storageTipEn: parseOptionalString(map['storageTipEn']),
      storageTip: parseOptionalString(map['storageTip']),
      unit: unit,
      pricePerKg:
          parseOptionalNum(map['pricePerKg']) ??
          (unit == ProductUnit.piece ? null : unitPrice),
      pricePerPiece:
          parseOptionalNum(map['pricePerPiece']) ??
          (unit == ProductUnit.piece ? unitPrice : null),
      offerPrice: parseOptionalNum(map['offerPrice']),
      offerEndsAt: parseOptionalDate(map['offerEndsAt']),
      isSeasonalOffer: map['isSeasonalOffer'] == true,
      nameAr: parseOptionalString(map['nameAr']),
      nameEn: parseOptionalString(map['nameEn']),
      categoryId: parseOptionalString(map['categoryId']),
      stock: (map['stock'] as num?)?.toInt(),
      isActive: map['isActive'] != false,
    );
  }
  const ProductEntity({
    required this.name,
    required this.id,
    required this.code,
    required this.description,
    required this.price,
    required this.isFeaturedItem,
    this.imageURL,
    required this.expiryMonth,
    required this.numberOfCalories,
    required this.uintAmount,
    this.isOrganic = false,
    this.avgRating = 0,
    this.ratingCount = 0,
    required this.reviews,
    this.isFavorite = false,
    this.harvestDate,
    this.originAr,
    this.originEn,
    this.origin,
    this.ripenessTipAr,
    this.ripenessTipEn,
    this.ripenessTip,
    this.storageTipAr,
    this.storageTipEn,
    this.storageTip,
    this.unit,
    this.pricePerKg,
    this.pricePerPiece,
    this.offerPrice,
    this.offerEndsAt,
    this.isSeasonalOffer = false,
    this.nameAr,
    this.nameEn,
    this.categoryId,
    this.stock,
    this.isActive = true,
  });

  final String name;
  final String id;
  final String code;
  final String description;
  final num price;
  final bool isFeaturedItem;
  final String? imageURL;
  final int expiryMonth;
  final int numberOfCalories;
  final int uintAmount;
  final bool isOrganic;
  final num avgRating;
  final int ratingCount;
  final List<ReviewEntity> reviews;
  final bool isFavorite;

  /// Additive optional Phase 4 PR3 fields. All absent on
  /// products that predate them; the UI hides each section
  /// gracefully when its data is missing.
  final DateTime? harvestDate;
  final String? originAr;
  final String? originEn;

  /// Single-language origin/governorate fallback.
  final String? origin;
  final String? ripenessTipAr;
  final String? ripenessTipEn;
  final String? ripenessTip;
  final String? storageTipAr;
  final String? storageTipEn;
  final String? storageTip;

  /// Declared selling unit, when the backend sends one.
  final ProductUnit? unit;
  final double? pricePerKg;
  final double? pricePerPiece;

  /// Seasonal offer: a real stored offer price and/or flag,
  /// with an optional end date for the countdown. No discount
  /// is ever invented client-side.
  final double? offerPrice;
  final DateTime? offerEndsAt;
  final bool isSeasonalOffer;

  /// Additive optional Phase 4 PR4 admin fields. Absent on
  /// older products: no localized name (the shared [name]
  /// shows), unknown stock, and active in the storefront.
  final String? nameAr;
  final String? nameEn;
  final String? categoryId;
  final int? stock;
  final bool isActive;

  /// Display name for the locale, falling back to [name].
  String nameFor({required bool isArabic}) =>
      localizedOptional(
        isArabic: isArabic,
        arabic: nameAr,
        english: nameEn,
        shared: name,
      ) ??
      name;

  /// Unit this product is sold by when the customer does not
  /// choose: the declared unit, else kg (the historic label).
  ProductUnit get defaultUnit => unit ?? ProductUnit.kg;

  String? originFor({required bool isArabic}) => localizedOptional(
    isArabic: isArabic,
    arabic: originAr,
    english: originEn,
    shared: origin,
  );

  String? ripenessTipFor({required bool isArabic}) => localizedOptional(
    isArabic: isArabic,
    arabic: ripenessTipAr,
    english: ripenessTipEn,
    shared: ripenessTip,
  );

  String? storageTipFor({required bool isArabic}) => localizedOptional(
    isArabic: isArabic,
    arabic: storageTipAr,
    english: storageTipEn,
    shared: storageTip,
  );

  /// Reviews customers may see (Stage 5 moderation).
  List<ReviewEntity> get visibleReviews =>
      reviews.where((review) => review.isVisible).toList();

  bool isReviewExist(ReviewEntity review) {
    return reviews.any((existingReview) => existingReview.id == review.id);
  }

  void addReview(ReviewEntity newReview) {
    if (!isReviewExist(newReview)) {
      reviews.add(newReview);
    }
  }

  ProductModel toModel() => ProductModel(
    name: name,
    code: code,
    id: id,
    description: description,
    price: price,
    isFeaturedItem: isFeaturedItem,
    imageURL: imageURL,
    expiryMonth: expiryMonth,
    numberOfCalories: numberOfCalories,
    uintAmount: uintAmount,
    isOrganic: isOrganic,
    avgRating: avgRating,
    ratingCount: ratingCount,
    sellingCount: 0,
    reviews: reviews.map((e) => e.toModel()).toList(),
    isFavorite: isFavorite,
    harvestDate: harvestDate,
    originAr: originAr,
    originEn: originEn,
    origin: origin,
    ripenessTipAr: ripenessTipAr,
    ripenessTipEn: ripenessTipEn,
    ripenessTip: ripenessTip,
    storageTipAr: storageTipAr,
    storageTipEn: storageTipEn,
    storageTip: storageTip,
    unit: unit,
    pricePerKg: pricePerKg,
    pricePerPiece: pricePerPiece,
    offerPrice: offerPrice,
    offerEndsAt: offerEndsAt,
    isSeasonalOffer: isSeasonalOffer,
    nameAr: nameAr,
    nameEn: nameEn,
    categoryId: categoryId,
    stock: stock,
    isActive: isActive,
  );

  static ProductEntity fromModel(ProductModel model) => model.toEntity();

  Map<String, dynamic> toMap() => toModel().toJson();

  ProductEntity copyWith({
    String? name,
    String? id,
    String? code,
    String? description,
    num? price,
    bool? isFeaturedItem,
    String? imageURL,
    int? expiryMonth,
    int? numberOfCalories,
    int? uintAmount,
    bool? isOrganic,
    num? avgRating,
    int? ratingCount,
    List<ReviewEntity>? reviews,
    bool? isFavorite,
    DateTime? harvestDate,
    String? originAr,
    String? originEn,
    String? origin,
    String? ripenessTipAr,
    String? ripenessTipEn,
    String? ripenessTip,
    String? storageTipAr,
    String? storageTipEn,
    String? storageTip,
    ProductUnit? unit,
    double? pricePerKg,
    double? pricePerPiece,
    double? offerPrice,
    DateTime? offerEndsAt,
    bool? isSeasonalOffer,
    String? nameAr,
    String? nameEn,
    String? categoryId,
    int? stock,
    bool? isActive,
  }) {
    return ProductEntity(
      name: name ?? this.name,
      id: id ?? this.id,
      code: code ?? this.code,
      description: description ?? this.description,
      price: price ?? this.price,
      isFeaturedItem: isFeaturedItem ?? this.isFeaturedItem,
      imageURL: imageURL ?? this.imageURL,
      expiryMonth: expiryMonth ?? this.expiryMonth,
      numberOfCalories: numberOfCalories ?? this.numberOfCalories,
      uintAmount: uintAmount ?? this.uintAmount,
      isOrganic: isOrganic ?? this.isOrganic,
      avgRating: avgRating ?? this.avgRating,
      ratingCount: ratingCount ?? this.ratingCount,
      reviews: reviews ?? this.reviews,
      isFavorite: isFavorite ?? this.isFavorite,
      harvestDate: harvestDate ?? this.harvestDate,
      originAr: originAr ?? this.originAr,
      originEn: originEn ?? this.originEn,
      origin: origin ?? this.origin,
      ripenessTipAr: ripenessTipAr ?? this.ripenessTipAr,
      ripenessTipEn: ripenessTipEn ?? this.ripenessTipEn,
      ripenessTip: ripenessTip ?? this.ripenessTip,
      storageTipAr: storageTipAr ?? this.storageTipAr,
      storageTipEn: storageTipEn ?? this.storageTipEn,
      storageTip: storageTip ?? this.storageTip,
      unit: unit ?? this.unit,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      pricePerPiece: pricePerPiece ?? this.pricePerPiece,
      offerPrice: offerPrice ?? this.offerPrice,
      offerEndsAt: offerEndsAt ?? this.offerEndsAt,
      isSeasonalOffer: isSeasonalOffer ?? this.isSeasonalOffer,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      categoryId: categoryId ?? this.categoryId,
      stock: stock ?? this.stock,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  List<Object?> get props => [code];
}
