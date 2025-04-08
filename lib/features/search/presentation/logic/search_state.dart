import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/search/domain/entities/product_entity.dart';


abstract class SearchState {}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchSuccess extends SearchState {

  SearchSuccess(this.results);
  final List<ProductEntity> results;
}

class SearchError extends SearchState {

  SearchError(this.message);
  final String message;
}