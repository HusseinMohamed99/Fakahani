import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/product_options.dart';
import 'package:fakahani/core/models/review_model.dart';

class ProductModel {
  factory ProductModel.fromEntity(ProductEntity entity) {
    return ProductModel(
      name: entity.name,
      id: entity.id,
      code: entity.code,
      price: entity.price,
      description: entity.description,
      imageURL: entity.imageURL,
      expiryMonth: entity.expiryMonth,
      numberOfCalories: entity.numberOfCalories,
      uintAmount: entity.uintAmount,
      isOrganic: entity.isOrganic,
      avgRating: entity.avgRating,
      ratingCount: entity.ratingCount,
      sellingCount: 0,
      reviews: entity.reviews.map(ReviewModel.fromEntity).toList(),
      isFeaturedItem: entity.isFeaturedItem,
      isFavorite: entity.isFavorite,
      harvestDate: entity.harvestDate,
      originAr: entity.originAr,
      originEn: entity.originEn,
      origin: entity.origin,
      ripenessTipAr: entity.ripenessTipAr,
      ripenessTipEn: entity.ripenessTipEn,
      ripenessTip: entity.ripenessTip,
      storageTipAr: entity.storageTipAr,
      storageTipEn: entity.storageTipEn,
      storageTip: entity.storageTip,
      unit: entity.unit,
      pricePerKg: entity.pricePerKg,
      pricePerPiece: entity.pricePerPiece,
      offerPrice: entity.offerPrice,
      offerEndsAt: entity.offerEndsAt,
      isSeasonalOffer: entity.isSeasonalOffer,
      nameAr: entity.nameAr,
      nameEn: entity.nameEn,
      categoryId: entity.categoryId,
      stock: entity.stock,
      isActive: entity.isActive,
    );
  }
  ProductModel({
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
    required this.sellingCount,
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

  /// Tolerant parsing: every additive Phase 4 PR3 field is
  /// optional, and legacy required fields fall back to safe
  /// defaults instead of crashing the catalogue on one bad
  /// document. `unitPrice` is read as the price of the
  /// declared [unit] (kg when no unit is declared).
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final unit = ProductUnit.parse(json['unit']);
    final unitPrice = parseOptionalNum(json['unitPrice']);
    return ProductModel(
      name: json['name']?.toString() ?? '',
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: (json['price'] as num?) ?? 0,
      isFeaturedItem: json['isFeaturedItem'] == true,
      imageURL: json['imageURL']?.toString(),
      expiryMonth: (json['expiryMonth'] as num?)?.toInt() ?? 0,
      numberOfCalories: (json['numberOfCalories'] as num?)?.toInt() ?? 0,
      uintAmount: (json['uintAmount'] as num?)?.toInt() ?? 1,
      isOrganic: json['isOrganic'] == true,
      avgRating: (json['avgRating'] as num?) ?? 0,
      ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
      sellingCount: (json['sellingCount'] as num?) ?? 0,
      reviews: (json['reviews'] as List<dynamic>? ?? [])
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => ReviewModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      // Per-user only; see ProductEntity.fromMap.
      isFavorite: false,
      harvestDate: parseOptionalDate(json['harvestDate']),
      originAr: parseOptionalString(json['originAr'] ?? json['governorateAr']),
      originEn: parseOptionalString(json['originEn'] ?? json['governorateEn']),
      origin: parseOptionalString(json['origin'] ?? json['governorate']),
      ripenessTipAr: parseOptionalString(json['ripenessTipAr']),
      ripenessTipEn: parseOptionalString(json['ripenessTipEn']),
      ripenessTip: parseOptionalString(json['ripenessTip']),
      storageTipAr: parseOptionalString(json['storageTipAr']),
      storageTipEn: parseOptionalString(json['storageTipEn']),
      storageTip: parseOptionalString(json['storageTip']),
      unit: unit,
      pricePerKg:
          parseOptionalNum(json['pricePerKg']) ??
          (unit == ProductUnit.piece ? null : unitPrice),
      pricePerPiece:
          parseOptionalNum(json['pricePerPiece']) ??
          (unit == ProductUnit.piece ? unitPrice : null),
      offerPrice: parseOptionalNum(json['offerPrice']),
      offerEndsAt: parseOptionalDate(json['offerEndsAt']),
      isSeasonalOffer: json['isSeasonalOffer'] == true,
      nameAr: parseOptionalString(json['nameAr']),
      nameEn: parseOptionalString(json['nameEn']),
      categoryId: parseOptionalString(json['categoryId']),
      stock: (json['stock'] as num?)?.toInt(),
      isActive: json['isActive'] != false,
    );
  }

  ProductEntity toEntity() {
    return ProductEntity(
      name: name,
      id: id,
      code: code,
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
      reviews: reviews.map((e) => e.toEntity()).toList(),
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
  }

  final String name;
  final String id;
  final String code;
  final String description;
  final num price;
  final bool isFeaturedItem;
  String? imageURL;
  final int expiryMonth;
  final int numberOfCalories;
  final int uintAmount;
  final bool isOrganic;
  final num avgRating;
  final int ratingCount;
  final num sellingCount;
  final List<ReviewModel> reviews;
  final bool isFavorite;

  /// Additive optional Phase 4 PR3 fields (see ProductEntity).
  final DateTime? harvestDate;
  final String? originAr;
  final String? originEn;
  final String? origin;
  final String? ripenessTipAr;
  final String? ripenessTipEn;
  final String? ripenessTip;
  final String? storageTipAr;
  final String? storageTipEn;
  final String? storageTip;
  final ProductUnit? unit;
  final double? pricePerKg;
  final double? pricePerPiece;
  final double? offerPrice;
  final DateTime? offerEndsAt;
  final bool isSeasonalOffer;

  /// Additive optional Phase 4 PR4 admin fields (see
  /// ProductEntity).
  final String? nameAr;
  final String? nameEn;
  final String? categoryId;
  final int? stock;
  final bool isActive;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'id': id,
      'code': code,
      'description': description,
      'price': price,
      'isFeaturedItem': isFeaturedItem,
      'imageURL': imageURL,
      'expiryMonth': expiryMonth,
      'numberOfCalories': numberOfCalories,
      'uintAmount': uintAmount,
      'isOrganic': isOrganic,
      'avgRating': avgRating,
      'ratingCount': ratingCount,
      'sellingCount': sellingCount,
      'reviews': reviews.map((e) => e.toJson()).toList(),
      if (harvestDate != null) 'harvestDate': harvestDate!.toIso8601String(),
      if (originAr != null) 'originAr': originAr,
      if (originEn != null) 'originEn': originEn,
      if (origin != null) 'origin': origin,
      if (ripenessTipAr != null) 'ripenessTipAr': ripenessTipAr,
      if (ripenessTipEn != null) 'ripenessTipEn': ripenessTipEn,
      if (ripenessTip != null) 'ripenessTip': ripenessTip,
      if (storageTipAr != null) 'storageTipAr': storageTipAr,
      if (storageTipEn != null) 'storageTipEn': storageTipEn,
      if (storageTip != null) 'storageTip': storageTip,
      if (unit != null) 'unit': unit!.storageValue,
      if (pricePerKg != null) 'pricePerKg': pricePerKg,
      if (pricePerPiece != null) 'pricePerPiece': pricePerPiece,
      if (offerPrice != null) 'offerPrice': offerPrice,
      if (offerEndsAt != null) 'offerEndsAt': offerEndsAt!.toIso8601String(),
      if (isSeasonalOffer) 'isSeasonalOffer': true,
      if (nameAr != null) 'nameAr': nameAr,
      if (nameEn != null) 'nameEn': nameEn,
      if (categoryId != null) 'categoryId': categoryId,
      if (stock != null) 'stock': stock,
      'isActive': isActive,
    };
  }
}
