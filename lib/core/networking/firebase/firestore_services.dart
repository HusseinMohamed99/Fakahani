import 'package:fakahani/core/networking/firebase/database_service.dart';

class FirestoreServices implements DatabaseServices {
  @override
  Future<void> addData({
    required String path,
    required Map<String, dynamic> data,
  }) {
    throw UnimplementedError();
  }
}
