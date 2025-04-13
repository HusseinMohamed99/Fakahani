import 'package:fakahani/core/models/review_model.dart';

class ReviewEntity {
  ReviewEntity({
    required this.name,
    required this.image,
    required this.ratting,
    required this.date,
    required this.reviewDescription,
  });

  final String name;
  final String image;
  final num ratting;
  final String date;
  final String reviewDescription;

  // Convert ReviewEntity to ReviewModel
  ReviewModel toModel() {
    return ReviewModel(
      name: name,
      image: image,
      ratting: ratting,
      date: date,
      reviewDescription: reviewDescription,
    );
  }

  // Convert ReviewEntity to Map<String, dynamic> for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'image': image,
      'ratting': ratting,
      'date': date,
      'reviewDescription': reviewDescription,
    };
  }

  // Factory method to create a ReviewEntity from Firestore Map
  factory ReviewEntity.fromMap(Map<String, dynamic> map) {
    return ReviewEntity(
      name: map['name'],
      image: map['image'],
      ratting: map['ratting'],
      date: map['date'],
      reviewDescription: map['reviewDescription'],
    );
  }
}
