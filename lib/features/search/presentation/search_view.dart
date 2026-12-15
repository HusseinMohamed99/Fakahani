import 'dart:async';

import 'package:fakahani/core/entities/catalog_category.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_state_view.dart';
import 'package:fakahani/core/widgets/app_text_field.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/core/widgets/product_grid_skeleton.dart';
import 'package:fakahani/core/widgets/products_grid_view.dart';
import 'package:fakahani/features/search/data/search_history_store.dart';
import 'package:fakahani/features/search/data/voice_search_service.dart';
import 'package:fakahani/features/search/domain/smart_search.dart';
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
  final SearchHistoryStore _historyStore = SearchHistoryStore();
  final VoiceSearchService _voice = VoiceSearchService();
  bool _listening = false;
  Timer? _debounce;
  String? _lastFavoriteToggleId;
  String _typedQuery = '';
  List<String> _history = const [];

  @override
  void initState() {
    super.initState();
    // Catalogue powers live suggestions + popular searches.
    final productsCubit = context.read<ProductsCubit>();
    if (productsCubit.state is! HomeProductsSuccess) {
      productsCubit.getHomeProducts();
    }
    _historyStore.load().then((history) {
      if (mounted) setState(() => _history = history);
    });
  }

  Future<void> _runSearch(String value) async {
    final query = value.trim();
    if (query.isEmpty) return;
    _debounce?.cancel();
    _controller.text = query;
    _controller.selection = TextSelection.collapsed(offset: query.length);
    setState(() => _typedQuery = query);
    unawaited(context.read<SearchCubit>().search(query));
    final history = await _historyStore.record(query);
    if (mounted) setState(() => _history = history);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    unawaited(_voice.stop());
    _controller.dispose();
    super.dispose();
  }

  Future<void> _toggleVoice() async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    if (_listening) {
      await _voice.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    final status = await _voice.start(
      isArabic: isArabic,
      onWords: (words, isFinal) {
        if (!mounted || words.trim().isEmpty) return;
        _controller.text = words;
        _controller.selection = TextSelection.collapsed(offset: words.length);
        setState(() => _typedQuery = words);
        if (isFinal) {
          setState(() => _listening = false);
          unawaited(_runSearch(words));
        } else {
          _onQueryChanged(words);
        }
      },
      onDone: () {
        if (mounted && _listening) setState(() => _listening = false);
      },
    );
    if (!mounted) return;
    if (status == VoiceSearchStatus.listening) {
      setState(() => _listening = true);
    } else {
      setState(() => _listening = false);
      context.showErrorSnackBar(
        status == VoiceSearchStatus.denied
            ? (isArabic
                  ? 'محتاجين إذن الميكروفون للبحث الصوتي'
                  : 'Microphone permission is needed for voice search')
            : (isArabic
                  ? 'البحث الصوتي مش متاح على الجهاز ده'
                  : 'Voice search is not available on this device'),
      );
    }
  }

  void _onQueryChanged(String value) {
    setState(() => _typedQuery = value);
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
            context.read<SearchCubit>().toggleFavoriteLocally(
              _lastFavoriteToggleId!,
            );
            _lastFavoriteToggleId = null;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(localization.general_error)));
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
                          setState(() => _typedQuery = '');
                          context.read<SearchCubit>().clearSearch();
                        },
                      ),
                      onChanged: _onQueryChanged,
                      onFieldSubmitted: _runSearch,
                    ),
                  ),
                  Gaps.w8,
                  IconButton.filled(
                    key: const ValueKey('voice-search-button'),
                    onPressed: _toggleVoice,
                    tooltip:
                        Localizations.localeOf(context).languageCode == 'ar'
                        ? 'بحث صوتي'
                        : 'Voice search',
                    style: IconButton.styleFrom(
                      backgroundColor: _listening
                          ? colors.accent
                          : colors.primaryContainer,
                      foregroundColor: _listening
                          ? colors.onAccent
                          : colors.primary,
                    ),
                    icon: Icon(_listening ? Icons.mic : Icons.mic_none),
                  ),
                  Gaps.w8,
                  BlocBuilder<SearchCubit, SearchState>(
                    builder: (context, state) {
                      final hasFilters =
                          state is SearchSuccess &&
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
            _smartPanel(context),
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
                            message:
                                localization.network_request_failed_message,
                            actionLabel: localization.retry,
                            onAction: () => context.read<SearchCubit>().retry(),
                          )
                        : AppStateView.error(
                            title: localization.something_went_wrong,
                            message: localization.general_error,
                            actionLabel: localization.retry,
                            onAction: () => context.read<SearchCubit>().retry(),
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
                  onAction: () => context.read<SearchCubit>().clearFilters(),
                )
              : ProductsGrid(
                  products: state.results,
                  onFavorite: _toggleFavorite,
                ),
        ),
      ],
    );
  }

  /// Smart-search panel: live suggestions while typing; when the
  /// field is empty, recent searches (clearable) + popular
  /// searches from real categories/products, each as ONE
  /// horizontally scrollable row.
  Widget _smartPanel(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final colors = context.colors;
    return BlocBuilder<ProductsCubit, ProductsState>(
      builder: (context, state) {
        final products = switch (state) {
          HomeProductsSuccess(:final products) => products,
          ProductsSuccess(:final products) => products,
          _ => const <ProductEntity>[],
        };
        final List<CatalogCategory> categories = state is HomeProductsSuccess
            ? state.categories
            : const [];
        if (_typedQuery.trim().isNotEmpty) {
          final suggestions = searchSuggestions(
            products: products,
            categories: categories,
            rawQuery: _typedQuery,
            isArabic: isArabic,
          );
          if (suggestions.isEmpty) return const SizedBox.shrink();
          return SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageHorizontal,
              ),
              itemCount: suggestions.length,
              separatorBuilder: (_, _) => Gaps.w8,
              itemBuilder: (context, index) {
                final suggestion = suggestions[index];
                return ActionChip(
                  avatar: FakahaniIcon(
                    suggestion.isCategory
                        ? FakahaniIconKind.categories
                        : FakahaniIconKind.search,
                    size: 18,
                    color: colors.primary,
                  ),
                  label: Text(suggestion.label),
                  backgroundColor: colors.primaryContainer,
                  side: BorderSide(color: colors.accent),
                  onPressed: () => _runSearch(suggestion.query),
                );
              },
            ),
          );
        }
        final popular = popularSearches(
          products: products,
          categories: categories,
          isArabic: isArabic,
        );
        if (_history.isEmpty && popular.isEmpty) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_history.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageHorizontal,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        isArabic ? 'بحثت عنه قبل كده' : 'Recent searches',
                        style: context.textStyles.titleMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        await _historyStore.clear();
                        if (mounted) setState(() => _history = const []);
                      },
                      child: Text(isArabic ? 'مسح الكل' : 'Clear all'),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageHorizontal,
                  ),
                  itemCount: _history.length,
                  separatorBuilder: (_, _) => Gaps.w8,
                  itemBuilder: (context, index) {
                    final entry = _history[index];
                    return InputChip(
                      label: Text(entry),
                      onPressed: () => _runSearch(entry),
                      onDeleted: () async {
                        final next = await _historyStore.remove(entry);
                        if (mounted) setState(() => _history = next);
                      },
                    );
                  },
                ),
              ),
            ],
            if (popular.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  AppSpacing.sm,
                  AppSpacing.pageHorizontal,
                  AppSpacing.xs,
                ),
                child: Text(
                  isArabic ? 'الأكثر بحثًا' : 'Popular searches',
                  style: context.textStyles.titleMedium,
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageHorizontal,
                  ),
                  itemCount: popular.length,
                  separatorBuilder: (_, _) => Gaps.w8,
                  itemBuilder: (context, index) {
                    final entry = popular[index];
                    return ActionChip(
                      avatar: FakahaniIcon(
                        FakahaniIconKind.leaf,
                        size: 18,
                        color: colors.primary,
                      ),
                      label: Text(entry),
                      onPressed: () => _runSearch(entry),
                    );
                  },
                ),
              ),
            ],
            Gaps.h8,
          ],
        );
      },
    );
  }
}
