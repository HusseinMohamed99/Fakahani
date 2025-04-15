import 'package:equatable/equatable.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/models/product_model.dart';

class ProductEntity extends Equatable {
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
        id:id,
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
      );

  static ProductEntity fromModel(ProductModel model) => ProductEntity(
        name: model.name,
         id:model.id,
        code: model.code,
        description: model.description,
        price: model.price,
        isFeaturedItem: model.isFeaturedItem,
        imageURL: model.imageURL,
        expiryMonth: model.expiryMonth,
        numberOfCalories: model.numberOfCalories,
        uintAmount: model.uintAmount,
        isOrganic: model.isOrganic,
        avgRating: model.avgRating,
        ratingCount: model.ratingCount,
        reviews: model.reviews.map((e) => e.toEntity()).toList(),
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'code': code,
        'id': id,
        'price': price,
        'description': description,
        'imageURL': imageURL,
        'isFeaturedItem': isFeaturedItem,
        'expiryMonth': expiryMonth,
        'numberOfCalories': numberOfCalories,
        'uintAmount': uintAmount,
        'isOrganic': isOrganic,
        'avgRating': avgRating,
        'ratingCount': ratingCount,
        'reviews': reviews.map((e) => e.toMap()).toList(),
      };

  factory ProductEntity.fromMap(Map<String, dynamic> map) {
    return ProductEntity(
      name: map['name'],
      id: map['id'],
      code: map['code'],
      price: map['price'],
      description: map['description'],
      imageURL: map['imageURL'],
      isFeaturedItem: map['isFeaturedItem'],
      expiryMonth: map['expiryMonth'],
      numberOfCalories: map['numberOfCalories'],
      uintAmount: map['uintAmount'],
      isOrganic: map['isOrganic'],
      avgRating: map['avgRating'],
      ratingCount: map['ratingCount'],
      reviews: (map['reviews'] as List<dynamic>? ?? [])
          .map((e) => ReviewEntity.fromMap(e))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [code];
}
