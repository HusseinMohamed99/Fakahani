import 'package:fakahani/core/entities/product_entity.dart';

ProductEntity getDummyProduct() {
  return const ProductEntity(
    id: '',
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
