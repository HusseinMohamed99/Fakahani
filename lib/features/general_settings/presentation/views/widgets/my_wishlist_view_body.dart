import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/fruit_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MyWishlistViewBody extends StatelessWidget {
  const MyWishlistViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 163 / 214,
            crossAxisSpacing: kSpacingDefault.w,
            mainAxisSpacing: kSpacingSmall.h,
          ),
          itemBuilder: (context, index) {
            return FruitItem(
              index: index,
              isFavorite: true,
              productEntity: const ProductEntity(
                id:'',
                name: '',
                price: 0.0,
                imageURL: '',
                expiryMonth: 3,
                description: '',
                isFeaturedItem: false,
                numberOfCalories: 100,
                uintAmount: 67,
                code: '#456123',
                reviews: [],
              ), addCartFunction: () {  },
            );
          },
          itemCount: 8,
        ),
      ],
    ).allPadding(
      vPadding: kPaddingDefaultVertical,
      hPadding: kPaddingDefaultHorizontal,
    );
  }
}
