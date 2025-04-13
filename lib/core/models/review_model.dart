import 'package:fakahani/core/entities/review_entity.dart';

class ReviewModel {
  ReviewModel({
    required this.name,
    required this.image,
    required this.ratting,
    required this.date,
    required this.reviewDescription,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      name: json['name'] ?? '',  // إذا كانت null يتم تعيين قيمة افتراضية
      image: json['image'] ?? '',
      ratting: json['ratting'] ?? 0,  // تعيين قيمة افتراضية
      date: json['date'] ?? '',
      reviewDescription: json['reviewDescription'] ?? '',
    );
  }

  factory ReviewModel.fromEntity(ReviewEntity reviewEntity) {
    return ReviewModel(
      name: reviewEntity.name,
      image: reviewEntity.image,
      ratting: reviewEntity.ratting,
      date: reviewEntity.date,
      reviewDescription: reviewEntity.reviewDescription,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'image': image,
      'ratting': ratting,
      'date': date,
      'reviewDescription': reviewDescription,
    };
  }

  ReviewEntity toEntity() {
    return ReviewEntity(
      name: name,
      image: image,
      ratting: ratting,
      date: date,
      reviewDescription: reviewDescription,
    );
  }

  final String name;
  final String image;
  final num ratting;
  final String date;
  final String reviewDescription;
}
