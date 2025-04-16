import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/models/review_model.dart';

class ProductModel {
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
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      name: json['name'],
      id: json['id'],
      code: json['code'],
      description: json['description'],
      price: json['price'],
      isFeaturedItem: json['isFeaturedItem'],
      imageURL: json['imageURL'],
      expiryMonth: json['expiryMonth'],
      numberOfCalories: json['numberOfCalories'],
      uintAmount: json['uintAmount'],
      isOrganic: json['isOrganic'],
      avgRating: json['avgRating'],
      ratingCount: json['ratingCount'],
      sellingCount: json['sellingCount'],
      reviews:
          json['reviews'] != null
              ? List<ReviewModel>.from(
                json['reviews'].map((e) => ReviewModel.fromJson(e)),
              )
              : [],
               isFavorite: json['isFavorite'] ?? false,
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
       'isFavorite': isFavorite, 
    };
  }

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
      sellingCount: 0, // Default value
      reviews: entity.reviews.map((e) => ReviewModel.fromEntity(e)).toList(),
      isFeaturedItem: entity.isFeaturedItem,
      isFavorite: entity.isFavorite,
    );
  }
}
