import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/widgets/custom_primary_app_bar.dart';
import 'package:fakahani/core/widgets/custom_search_text_field.dart';
import 'package:fakahani/features/home/presentation/views/widgets/best_selling_header.dart';
import 'package:fakahani/features/home/presentation/views/widgets/our_products_horizontal_list_view.dart';
import 'package:fakahani/features/home/presentation/views/widgets/products_grid_view_bloc_builder.dart';
import 'package:fakahani/features/home/presentation/views/widgets/products_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductsViewBody extends StatelessWidget {
  const ProductsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [CustomPrimaryAppBar(
                  title: context.localization.products,
                  isLeading: false,
                ),verticalSpacing(kSpacingDefault),
        Expanded(
          child: CustomScrollView(
            slivers: [
          
              const SliverToBoxAdapter(child: CustomSearchTextField()),
              SliverToBoxAdapter(child: verticalSpacing(kSpacingMedium)),
              const SliverToBoxAdapter(child: ProductsHeader()),
              SliverToBoxAdapter(child: verticalSpacing(kSpacingSmall)),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: context.height * 0.11,
                  child: BlocBuilder<ProductsCubit, ProductsState>(
                    builder: (context, state) {
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          if (state is ProductsSuccess) {
                            return OurProductsHorizontalListView(
                              productEntity: state.products[index],
                            );
                          } else {
                            return const SizedBox();
                          }
                        },
                        itemCount: 6,
                      );
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(child: verticalSpacing(kSpacingDefault)),
              const SliverToBoxAdapter(child: BestSellingHeader()),
              SliverToBoxAdapter(child: verticalSpacing(kSpacingSmall)),
              const ProductsGridViewBlocBuilder(),
            ],
          ),
        ),
      ],
    ).allPadding(
            vPadding: kPaddingDefaultVertical,
            hPadding: kPaddingDefaultHorizontal,
          );
  }
}
