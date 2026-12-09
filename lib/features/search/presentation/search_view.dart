import 'dart:async';

import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:fakahani/core/widgets/app_text_field.dart';
import 'package:fakahani/core/widgets/product_grid_skeleton.dart';
import 'package:fakahani/core/widgets/products_grid_view.dart';
import 'package:fakahani/features/search/presentation/logic/search_cubit.dart';
import 'package:fakahani/features/search/presentation/logic/search_state.dart';
import 'package:fakahani/features/search/presentation/widgets/search_filter_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Search with live query (debounced), sort chips, and a
/// filter sheet (price range, min rating, organic/featured).
/// Results use the identity product cards with cart counters
/// and favorite toggles; loading is a shimmer skeleton and
/// empty/error/offline use [AppStateView].
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  String? _lastFavoriteToggleId;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<SearchCubit>().search(value);
    });
  }

  void _toggleFavorite(ProductEntity product) {
    _lastFavoriteToggleId = product.id;
    context.read<SearchCubit>().toggleFavoriteLocally(product.id);
    context.read<ProductsCubit>().toggleFavorite(product);
  }

  void _openFilters(SearchSuccess state) {
    final searchCubit = context.read<SearchCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SearchFilterSheet(
          criteria: state.criteria,
          bounds: productPriceBounds(state.allResults),
          onApply: searchCubit.updateCriteria,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    return Scaffold(
      appBar: AppBar(title: Text(localization.search_view)),
      body: BlocListener<ProductsCubit, ProductsState>(
        listener: (context, state) {
          // Favorite persistence failed: revert the local flip.
          if (state is ProductsError && _lastFavoriteToggleId != null) {
            context
                .read<SearchCubit>()
                .toggleFavoriteLocally(_lastFavoriteToggleId!);
            _lastFavoriteToggleId = null;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(localization.general_error)),
            );
          }
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.md,
                AppSpacing.pageHorizontal,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _controller,
                      hintText: localization.searchByProductName,
                      textInputAction: TextInputAction.search,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          context.read<SearchCubit>().clearSearch();
                        },
                      ),
                      onChanged: _onQueryChanged,
                      onFieldSubmitted: (value) {
                        _debounce?.cancel();
                        context.read<SearchCubit>().search(value);
                      },
                    ),
                  ),
                  Gaps.w8,
                  BlocBuilder<SearchCubit, SearchState>(
                    builder: (context, state) {
                      final hasFilters = state is SearchSuccess &&
                          state.criteria.hasActiveFilters;
                      return IconButton.filled(
                        onPressed: state is SearchSuccess
                            ? () => _openFilters(state)
                            : null,
                        style: IconButton.styleFrom(
                          backgroundColor: hasFilters
                              ? colors.primary
                              : colors.primaryContainer,
                          foregroundColor: hasFilters
                              ? colors.onPrimary
                              : colors.primary,
                        ),
                        icon: const Icon(Icons.tune),
                      );
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<SearchCubit, SearchState>(
                builder: (context, state) {
                  if (state is SearchLoading) {
                    return const ProductGridSkeleton();
                  }
                  if (state is SearchError) {
                    final offline = looksLikeOfflineError(state.message);
                    return offline
                        ? AppStateView.offline(
                            title: localization.something_went_wrong,
                            message: localization
                                .network_request_failed_message,
                            actionLabel: localization.retry,
                            onAction: () =>
                                context.read<SearchCubit>().retry(),
                          )
                        : AppStateView.error(
                            title: localization.something_went_wrong,
                            message: localization.general_error,
                            actionLabel: localization.retry,
                            onAction: () =>
                                context.read<SearchCubit>().retry(),
                          );
                  }
                  if (state is SearchSuccess) {
                    return _results(context, state);
                  }
                  return AppStateView.empty(
                    icon: Icons.search,
                    title: localization.start_typing_to_search,
                    message: localization.searchByProductName,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _results(BuildContext context, SearchSuccess state) {
    final localization = context.localization;
    if (state.allResults.isEmpty) {
      return AppStateView.empty(
        icon: Icons.search_off,
        title: localization.no_products_found,
        message: localization.try_different_search,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal,
            ),
            itemCount: ProductSort.values.length,
            separatorBuilder: (context, index) => Gaps.w8,
            itemBuilder: (context, index) {
              final sort = ProductSort.values[index];
              return ChoiceChip(
                label: Text(productSortLabel(context, sort)),
                selected: state.criteria.sort == sort,
                showCheckmark: false,
                onSelected: (_) {
                  context.read<SearchCubit>().updateCriteria(
                        state.criteria.copyWith(sort: sort),
                      );
                },
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            AppSpacing.sm,
            AppSpacing.pageHorizontal,
            0,
          ),
          child: Text(
            '${state.results.length} ${localization.results}',
            style: context.textStyles.bodyMedium.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: state.results.isEmpty
              ? AppStateView.empty(
                  title: localization.no_products_found,
                  message: localization.try_different_search,
                  actionLabel: localization.clear_filters,
                  onAction: () =>
                      context.read<SearchCubit>().clearFilters(),
                )
              : ProductsGrid(
                  products: state.results,
                  onFavorite: _toggleFavorite,
                ),
        ),
      ],
    );
  }
}
