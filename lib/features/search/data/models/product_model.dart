import 'package:fakahani/features/search/domain/entities/product_entity.dart';

class SearchProductModel extends SearchProductEntity {
  const SearchProductModel({
    required super.id,
    required super.name,
    required super.imageUrl,
    required super.price,
  });

  factory SearchProductModel.fromFirestore(
    Map<String, dynamic> data,
    String docId,
  ) {
    return SearchProductModel(
      id: docId,
      name: data['name'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
    );
  }
}
