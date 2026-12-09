import 'package:fakahani/core/entities/product_options.dart';
import 'package:fakahani/core/models/review_model.dart';

class ReviewEntity {
  factory ReviewEntity.fromMap(Map<String, dynamic> map) {
    return ReviewEntity(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      image: map['image']?.toString() ?? '',
      ratting: (map['ratting'] as num?) ?? 0,
      date: map['date']?.toString() ?? '',
      reviewDescription:
          map['reviewDescription']?.toString() ?? '',
      photoUrl: parseOptionalString(map['photoUrl']),
      orderId: parseOptionalString(map['orderId']),
    );
  }
  ReviewEntity({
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

  /// Additive optional photo attached to the review. Displayed
  /// when present; uploading one needs the `image_picker`
  /// package, which is not a dependency yet (approval needed),
  /// so no attach UI is faked in this phase.
  final String? photoUrl;

  /// Additive: the delivered order this review came from.
  /// Used to prevent a duplicate review per order + product.
  final String? orderId;

  ReviewModel toModel() => ReviewModel(
        id: id,
        name: name,
        image: image,
        ratting: ratting,
        date: date,
        reviewDescription: reviewDescription,
        photoUrl: photoUrl,
        orderId: orderId,
      );

  Map<String, dynamic> toMap() {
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

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReviewEntity && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
