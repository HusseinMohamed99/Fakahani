import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';

abstract class SearchState {}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

/// [results] is what the grid shows (filter + sort applied);
/// [allResults] is the raw backend answer, kept so the
/// filter sheet can bound its price slider with real data
/// and the UI can tell "no matches" from "filtered out".
class SearchSuccess extends SearchState {
  SearchSuccess({
    required this.results,
    required this.allResults,
    required this.criteria,
    required this.query,
  });

  final List<ProductEntity> results;
  final List<ProductEntity> allResults;
  final ProductFilterCriteria criteria;
  final String query;
}

class SearchError extends SearchState {
  SearchError(this.message);
  final String message;
}
