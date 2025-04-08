import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fakahani/core/helpers/constants/firebase_keys.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';

class FirestoreServices implements DatabaseServices {
  FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  Future<void> addData({
    required String path,
    required Map<String, dynamic> data,
    String? documentID,
  }) async {
    if (documentID != null) {
      await firestore.collection(path).doc(documentID).set(data);
    } else {
      await firestore.collection(path).add(data);
    }
  }

@override
Future<dynamic> getData({
  required String path,
  String? documentID,
  Map<String, dynamic>? query,
}) async {
  if (documentID != null) {
    final documentResponse =
        await firestore.collection(path).doc(documentID).get();
    return documentResponse.data();
  } else {
    Query<Map<String, dynamic>> documentResponse = firestore.collection(path);
    if (query != null) {
      if (query.containsKey('searchField') && query.containsKey('searchQuery')) {
        final field = query['searchField'];
        final value = query['searchQuery'];
        documentResponse = documentResponse
            .where(field, isGreaterThanOrEqualTo: value)
            .where(field, isLessThan: value + 'z');
      }

      if (query.containsKey(FirebaseKeys.orderBy)) {
        final orderByField = query[FirebaseKeys.orderBy];
        final descending = query[FirebaseKeys.descending];
        documentResponse =
            documentResponse.orderBy(orderByField, descending: descending);
      }

      if (query.containsKey(FirebaseKeys.limit)) {
        final limit = query[FirebaseKeys.limit];
        if (limit is int) {
          documentResponse = documentResponse.limit(limit);
        }
      }
    }
    final result = await documentResponse.get();
    return result.docs.map((e) => e.data()).toList();
  }
}
  @override
  Future<bool> checkIfDocumentExists(
      {required String path, required String documentID}) async {
    final documentResponse =
        await firestore.collection(path).doc(documentID).get();
    return documentResponse.exists;
  }
}
