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

/// The cached user id, or null when nobody is signed in (or the
/// cache is not ready). For optional features — notifications,
/// push token registration — that must never crash signed-out.
/// The cached user, or null when nobody is signed in (or the
/// cache is not ready). For optional features — the admin
/// entry — that must never crash signed-out.
UserEntity? tryGetUser() {
  try {
    if (!CachingHelper.isInitialized) return null;
    final UserEntity user = getUser();
    return user.uId.isEmpty ? null : user;
  } catch (_) {
    return null;
  }
}

String? tryGetUserId() {
  try {
    if (!CachingHelper.isInitialized) return null;
    final id = getUser().uId;
    return id.isEmpty ? null : id;
  } catch (_) {
    return null;
  }
}
