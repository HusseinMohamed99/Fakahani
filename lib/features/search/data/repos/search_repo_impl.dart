import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/logic/search_normalization/search_normalization.dart';
import 'package:fakahani/core/models/product_model.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/search/domain/repos/search_repo.dart';

class SearchRepoImpl implements SearchRepo {

  SearchRepoImpl(this.db, {this.collectionPath = 'products'});
  final DatabaseServices db;
  final String collectionPath;

  /// Client-side over the catalogue: Firestore prefix search
  /// cannot do case-insensitive or Arabic-normalized matching
  /// (ة/ه, ي/ى, إ/ا, diacritics), and the fruit catalogue is
  /// small enough to filter locally. Matches name, Arabic
  /// name, English name and code; inactive products hide.
  @override
  Future<List<ProductEntity>> searchProducts(String query) async {
    final dynamic data = await db.getData(
      path: collectionPath,
      query: {},
    );
    if (data is! List) return const [];
    return data
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (e) => ProductModel.fromJson(
            Map<String, dynamic>.from(e),
          ).toEntity(),
        )
        .where((product) => product.isActive)
        .where(
          (product) => anySearchFieldMatches(
            [product.name, product.nameAr, product.nameEn, product.code],
            query,
          ),
        )
        .toList();
  }
}