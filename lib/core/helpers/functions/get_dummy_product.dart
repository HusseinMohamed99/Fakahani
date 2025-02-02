import 'dart:io';

import 'package:fakahani/core/entities/product_entity.dart';

ProductEntity getDummyProduct() {
  return ProductEntity(
    name: 'Organic Apple',
    code: 'APL123',
    description: 'Fresh organic apples from local farms.',
    price: 3.99,
    isFeaturedItem: true,
    image: File(''),
    expiryMonth: 12,
    numberOfCalories: 95,
    uintAmount: 5,
    isOrganic: true,
    avgRating: 4.5,
    ratingCount: 20,
    reviews: [],
    imageURL:
        'https://i5.walmartimages.com/seo/Fresh-Gala-Apple-Each_f46d4fa7-6108-4450-a610-cc95a1ca28c5_3.38c2c5b2f003a0aafa618f3b4dc3cbbd.jpeg',
  );
}

List<ProductEntity> getDummyProducts() {
  return List.generate(10, (index) => getDummyProduct());
}
