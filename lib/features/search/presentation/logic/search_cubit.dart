import 'package:fakahani/features/search/domain/repos/search_repo.dart';
import 'package:fakahani/features/search/presentation/logic/search_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchCubit extends Cubit<SearchState> {

  SearchCubit(this.searchRepo) : super(SearchInitial());
  final SearchRepo searchRepo;

  Future<void> search(String query) async {
    if (query.trim().isEmpty) return;

    emit(SearchLoading());
    try {
      final results = await searchRepo.searchProducts(query.trim());
      emit(SearchSuccess(results));
    } catch (e) {
      emit(SearchError('Something went wrong: ${e.toString()}'));
    }
  }

  void clearSearch() {
    emit(SearchInitial());
  }
}