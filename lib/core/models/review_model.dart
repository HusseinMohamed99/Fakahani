import 'package:fakahani/core/entities/product_options.dart';
import 'package:fakahani/core/entities/review_entity.dart';

class ReviewModel {
  factory ReviewModel.fromJson(Map<String, dynamic> json) =>
      ReviewModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        image: json['image']?.toString() ?? '',
        ratting: (json['ratting'] as num?) ?? 0,
        date: json['date']?.toString() ?? '',
        reviewDescription:
            json['reviewDescription']?.toString() ?? '',
        photoUrl: parseOptionalString(json['photoUrl']),
        orderId: parseOptionalString(json['orderId']),
      );

  factory ReviewModel.fromEntity(ReviewEntity e) => ReviewModel(
        id: e.id,
        name: e.name,
        image: e.image,
        ratting: e.ratting,
        date: e.date,
        reviewDescription: e.reviewDescription,
        photoUrl: e.photoUrl,
        orderId: e.orderId,
      );
  ReviewModel({
    required this.id,
    required this.name,
    required this.image,
    required this.ratting,
    required this.date,
    required this.reviewDescription,
    this.photoUrl,
    this.orderId,
  });

  final String id;
  final String name;
  final String image;
  final num ratting;
  final String date;
  final String reviewDescription;

  /// Additive optional fields (see ReviewEntity).
  final String? photoUrl;
  final String? orderId;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'ratting': ratting,
      'date': date,
      'reviewDescription': reviewDescription,
      if (photoUrl != null) 'photoUrl': photoUrl,
      if (orderId != null) 'orderId': orderId,
    };
  }

  ReviewEntity toEntity() => ReviewEntity(
        id: id,
        name: name,
        image: image,
        ratting: ratting,
        date: date,
        reviewDescription: reviewDescription,
        photoUrl: photoUrl,
        orderId: orderId,
      );
}
