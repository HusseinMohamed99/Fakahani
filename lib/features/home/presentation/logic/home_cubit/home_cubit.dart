import 'package:bloc/bloc.dart';
import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/networking/firebase/firebase_auth_services.dart';
import 'package:fakahani/features/home/presentation/logic/home_cubit/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(
    this.firebaseAuthServices, {
    DatabaseServices? databaseServices,
  })  : _databaseServices = databaseServices,
        super(HomeInitial());
  final FirebaseAuthServices firebaseAuthServices;
  final DatabaseServices? _databaseServices;

  void logout() async {
    emit(HomeLoading());
    try {
      await firebaseAuthServices.logout();
      emit(LogoutSuccess());
    } catch (e) {
      emit(HomeError());
    }
  }

  /// Deletes the signed-in account AND its Firestore data.
  /// Order matters: the user document + subcollections
  /// (favorites/addresses/notifications) are deleted first,
  /// while the owner is still signed in and the rules allow
  /// it; only then is the Auth account deleted. If the
  /// Firestore cleanup fails, nothing is deleted and the UI
  /// reports failure honestly. If Auth then requires a
  /// recent sign-in, the user signs in again and retries —
  /// the cleanup is idempotent. Guarded: with no signed-in
  /// user it fails cleanly instead of crashing. On success
  /// the cached user data/token are cleared; the caller
  /// navigates to login.
  Future<bool> deleteAccount() async {
    if (!firebaseAuthServices.isLoggedIn()) {
      if (!isClosed) emit(DeleteAccountError());
      return false;
    }
    if (!isClosed) emit(HomeLoading());
    try {
      final userId =
          firebaseAuthServices.currentUserId ?? tryGetUserId();
      final db = _databaseServices;
      if (userId != null &&
          userId.isNotEmpty &&
          db is TransactionalDatabaseServices) {
        await (db as TransactionalDatabaseServices).deleteUserDocumentTree(userId);
      }
      await firebaseAuthServices.deleteUserAccount();
      await CachingHelper.removeData(SharedPrefKeys.userData);
      await CachingHelper.clearSecuredData(SharedPrefKeys.userToken);
      if (!isClosed) emit(DeleteAccountSuccess());
      return true;
    } catch (e) {
      if (!isClosed) emit(DeleteAccountError());
      return false;
    }
  }
}
