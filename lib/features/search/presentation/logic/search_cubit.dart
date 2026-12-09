import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/features/search/domain/repos/search_repo.dart';
import 'package:fakahani/features/search/presentation/logic/search_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Name search through the existing [SearchRepo] (Firestore
/// prefix match on `name`), with filter/sort applied locally
/// on the returned products via [applyProductFilter].
class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this.searchRepo) : super(SearchInitial());
  final SearchRepo searchRepo;

  List<ProductEntity> _allResults = const [];
  ProductFilterCriteria _criteria = const ProductFilterCriteria();
  String _query = '';

  ProductFilterCriteria get criteria => _criteria;
  String get query => _query;

  Future<void> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      clearSearch();
      return;
    }
    _query = trimmed;
    emit(SearchLoading());
    try {
      _allResults = await searchRepo.searchProducts(trimmed);
      _emitSuccess();
    } catch (e) {
      emit(SearchError(e.toString()));
    }
  }

  /// Re-runs the last query (error-state retry).
  Future<void> retry() => search(_query);

  void updateCriteria(ProductFilterCriteria criteria) {
    _criteria = criteria;
    if (state is SearchSuccess) _emitSuccess();
  }

  void clearFilters() {
    updateCriteria(_criteria.clearedFilters());
  }

  /// Flips the favorite flag in the local results so the card
  /// updates immediately; persistence is the caller's
  /// ProductsCubit job. Call again to revert on failure.
  void toggleFavoriteLocally(String productId) {
    _allResults = _allResults.map((product) {
      if (product.id != productId) return product;
      return product.copyWith(isFavorite: !product.isFavorite);
    }).toList();
    if (state is SearchSuccess) _emitSuccess();
  }

  void clearSearch() {
    _allResults = const [];
    _criteria = const ProductFilterCriteria();
    _query = '';
    emit(SearchInitial());
  }

  void _emitSuccess() {
    emit(
      SearchSuccess(
        results: applyProductFilter(_allResults, _criteria),
        allResults: _allResults,
        criteria: _criteria,
        query: _query,
      ),
    );
  }
}
