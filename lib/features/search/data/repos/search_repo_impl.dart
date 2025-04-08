import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/models/product_model.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/search/data/models/product_model.dart';
import 'package:fakahani/features/search/domain/entities/product_entity.dart';
import 'package:fakahani/features/search/domain/repos/search_repo.dart';

class SearchRepoImpl implements SearchRepo {

  SearchRepoImpl(this.db, {this.collectionPath = 'products'});
  final DatabaseServices db;
  final String collectionPath;

  @override
  Future<List<ProductEntity>> searchProducts(String query) async {
    final List<dynamic> data = await db.getData(
      path: collectionPath,
      query: {
        'searchField': 'name',
        'searchQuery': query,
      },
    ) as List<dynamic>;

    return data.map((e) => ProductModel.fromJson(e).toEntity()).toList();
  }
}