import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/features/auth/data/models/user_model.dart';
import 'package:fakahani/features/auth/domain/entities/user_entity.dart';

class FirestoreServices implements DatabaseServices {
  FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  Future<void> addData({
    required String path,
    required Map<String, dynamic> data,
  }) async {
    await firestore.collection(path).add(data);
  }

  @override
  Future<UserEntity> getUserData(
      {required String path, required String uId}) async {
    var documentResponse = await firestore.collection(path).doc(uId).get();
    return UserModel.fromJson(documentResponse.data() as Map<String, dynamic>);
  }
}
