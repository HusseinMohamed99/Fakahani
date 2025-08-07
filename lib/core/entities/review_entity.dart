import 'package:fakahani/core/models/review_model.dart';

class ReviewEntity {

  factory ReviewEntity.fromMap(Map<String, dynamic> map) {
    return ReviewEntity(
      id: map['id'] ?? '', // 👈 مهم جدًا
      name: map['name'] ?? '',
      image: map['image'] ?? '',
      ratting: map['ratting'] ?? 0,
      date: map['date'] ?? '',
      reviewDescription: map['reviewDescription'] ?? '',
    );
  }
  ReviewEntity({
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

  ReviewModel toModel() => ReviewModel(
        id: id,
        name: name,
        image: image,
        ratting: ratting,
        date: date,
        reviewDescription: reviewDescription,
      );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'ratting': ratting,
      'date': date,
      'reviewDescription': reviewDescription,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReviewEntity && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
