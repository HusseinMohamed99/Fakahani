import 'dart:convert';

import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/features/auth/data/models/user_model.dart';
import 'package:fakahani/features/auth/domain/entities/user_entity.dart';

UserEntity getUser() {
  final jsonString = CachingHelper.getData(SharedPrefKeys.userData);
  final userEntity = UserModel.fromJson(jsonDecode(jsonString));
  return userEntity;
}
