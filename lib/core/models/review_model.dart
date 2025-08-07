import 'package:fakahani/core/entities/review_entity.dart';

class ReviewModel {

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    image: json['image'] ?? '',
    ratting: json['ratting'] ?? 0,
    date: json['date'] ?? '',
    reviewDescription: json['reviewDescription'] ?? '',
  );

  factory ReviewModel.fromEntity(ReviewEntity e) => ReviewModel(
    id: e.id,
    name: e.name,
    image: e.image,
    ratting: e.ratting,
    date: e.date,
    reviewDescription: e.reviewDescription,
  );
  ReviewModel({
    required this.id,
    required this.name,
    required this.image,
    required this.ratting,
    required this.date,
    required this.reviewDescription,
  });

  final String id;
  final String name;
  final String image;
  final num ratting;
  final String date;
  final String reviewDescription;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'ratting': ratting,
      'date': date,
      'reviewDescription': reviewDescription,
    };
  }

  ReviewEntity toEntity() => ReviewEntity(
    id: id,
    name: name,
    image: image,
    ratting: ratting,
    date: date,
    reviewDescription: reviewDescription,
  );
}
