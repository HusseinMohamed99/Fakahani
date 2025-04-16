import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/helpers/functions/get_dummy_product.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/widgets/custom_error_widget.dart';
import 'package:fakahani/core/widgets/fruit_item.dart';
import 'package:fakahani/core/widgets/products_grid_view.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';

class MyWishlistViewBody extends StatelessWidget {
  const MyWishlistViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        BlocBuilder<ProductsCubit, ProductsState>(
          builder: (context, state) {
            if (state is ProductsSuccess) {
              return ProductsGridView(
                products: state.products,
                isFavorite: true,
              );
            } else if (state is ProductsError) {
              return SliverToBoxAdapter(
                child: CustomErrorWidget(errorMessage: state.message),
              );
            } else {
              return Skeletonizer.sliver(
                child: ProductsGridView(
                  isFavorite: true,
                  products: getDummyProducts(),
                ),
              );
            }
          },
        ),
      ],
    ).allPadding(
      vPadding: kPaddingDefaultVertical,
      hPadding: kPaddingDefaultHorizontal,
    );
  }
}
