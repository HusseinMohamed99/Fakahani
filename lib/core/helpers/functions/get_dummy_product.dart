import 'package:fakahani/core/entities/product_entity.dart';

ProductEntity getDummyProduct() {
  return ProductEntity(
    name: 'Apple',
    code: '123',
    description: 'Fresh apple',
    price: 2.5,
    reviews: [],
    expiryMonth: 6,
    numberOfCalories: 100,
    uintAmount: 1,
    isOrganic: true,
    isFeaturedItem: true,
    imageURL:
        'https://i.pinimg.com/736x/3e/da/ed/3edaede70d2984f7be1420fbc50d5eb3.jpg',
  );
}

List<ProductEntity> getDummyProducts() {
  return [
    getDummyProduct(),
    getDummyProduct(),
    getDummyProduct(),
    getDummyProduct(),
    getDummyProduct(),
  ];
}
