import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/custom_search_text_field.dart';
import 'package:fakahani/core/widgets/custom_secondary_app_bar.dart';
import 'package:fakahani/core/widgets/fruit_item.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/search/presentation/logic/search_cubit.dart';
import 'package:fakahani/features/search/presentation/logic/search_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchPage extends StatelessWidget {
  SearchPage({super.key});

  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final searchCubit = context.read<SearchCubit>();
    return Scaffold(
      appBar: customSecondaryAppBar(
        context,
        title: context.localization.search_view,
      ),
      body: Column(
        children: [
          CustomSearchTextField(
            readOnly: false,
            controller: searchController,
            onSubmitted: searchCubit.search,
            isSearcView: false,
            widget: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                searchController.clear();
                searchCubit.clearSearch();
              },
            ),
          ).allPadding(
            vPadding: kPaddingDefaultVertical,
            hPadding: kPaddingDefaultHorizontal,
          ),
          Expanded(
            child: BlocBuilder<SearchCubit, SearchState>(
              builder: (context, state) {
                if (state is SearchLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is SearchSuccess) {
                  if (state.results.isEmpty) {
                    return Center(
                      child: Text(context.localization.no_products_found),
                    );
                  }
                  return GridView.builder(
                    itemCount: state.results.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.75,
                        ),
                    itemBuilder: (context, index) {
                      final product = state.results[index];
                      return FruitItem(
                        productEntity: product,
                        index: index,
                        addCartFunction: () {},
                        addFavoriteFunction: (){},
                      );
                    },
                  );
                } else if (state is SearchError) {
                  return Center(child: Text(state.message));
                }
                return Center(
                  child: Text(context.localization.start_typing_to_search),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
