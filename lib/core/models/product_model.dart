import 'dart:io';

import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/models/review_model.dart';

class ProductModel {
  factory ProductModel.fromEntity(ProductEntity productEntity) {
    return ProductModel(
      name: productEntity.name,
      code: productEntity.code,
      description: productEntity.description,
      price: productEntity.price,
      isFeaturedItem: productEntity.isFeaturedItem,
      image: productEntity.image,
      imageURL: productEntity.imageURL,
      expiryMonth: productEntity.expiryMonth,
      numberOfCalories: productEntity.numberOfCalories,
      uintAmount: productEntity.uintAmount,
      isOrganic: productEntity.isOrganic,
      avgRating: productEntity.avgRating,
      ratingCount: productEntity.ratingCount,
      reviews: productEntity.reviews.map(ReviewModel.fromEntity).toList(),
    );
  }
  ProductModel({
    required this.name,
    required this.code,
    required this.description,
    required this.price,
    required this.isFeaturedItem,
    required this.image,
    this.imageURL,
    required this.expiryMonth,
    required this.numberOfCalories,
    required this.uintAmount,
    this.isOrganic = false,
    this.avgRating = 0,
    this.ratingCount = 0,
    required this.reviews,
  });

  final String name;
  final String code;
  final String description;
  final num price;
  final bool isFeaturedItem;
  final File image;
  String? imageURL;
  final int expiryMonth;
  final int numberOfCalories;
  final int uintAmount;
  final bool isOrganic;
  final num avgRating;
  final int ratingCount;
  final List<ReviewModel> reviews;
  toJson() => {
        'name': name,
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
        'reviews': reviews.map((e) => e.toJson()).toList(),
      };
}
