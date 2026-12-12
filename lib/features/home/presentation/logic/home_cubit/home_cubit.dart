import 'package:bloc/bloc.dart';
import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/networking/firebase/firebase_auth_services.dart';
import 'package:fakahani/features/home/presentation/logic/home_cubit/home_state.dart';

/// Outcome of an account-deletion attempt. [needsPassword]
/// means NOTHING was deleted yet: Firebase needs a recent
/// sign-in, so the UI asks for the password and retries.
enum DeleteAccountResult { success, needsPassword, failed }

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this.firebaseAuthServices, {DatabaseServices? databaseServices})
    : _databaseServices = databaseServices,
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

  /// Deletes the signed-in account AND its Firestore data,
  /// never leaving an Auth account without its profile
  /// (ACCOUNT-01): if Firebase would demand a recent
  /// sign-in, nothing is deleted and [needsPassword] is
  /// returned so the UI can collect the password first.
  /// With a password, reauthentication happens BEFORE any
  /// deletion; only then Firestore data, then Auth.
  Future<DeleteAccountResult> deleteAccount({String? password}) async {
    if (!firebaseAuthServices.isLoggedIn()) {
      if (!isClosed) emit(DeleteAccountError());
      return DeleteAccountResult.failed;
    }
    if (password == null && firebaseAuthServices.authNeedsRecentLogin) {
      return DeleteAccountResult.needsPassword;
    }
    if (!isClosed) emit(HomeLoading());
    try {
      if (password != null) {
        await firebaseAuthServices.reauthenticateWithPassword(password);
      }
      final userId = firebaseAuthServices.currentUserId ?? tryGetUserId();
      final db = _databaseServices;
      if (userId != null &&
          userId.isNotEmpty &&
          db is TransactionalDatabaseServices) {
        await (db as TransactionalDatabaseServices).deleteUserDocumentTree(
          userId,
        );
      }
      await firebaseAuthServices.deleteUserAccount();
      await CachingHelper.removeData(SharedPrefKeys.userData);
      await CachingHelper.clearSecuredData(SharedPrefKeys.userToken);
      if (!isClosed) emit(DeleteAccountSuccess());
      return DeleteAccountResult.success;
    } catch (e) {
      if (!isClosed) emit(DeleteAccountError());
      return DeleteAccountResult.failed;
    }
  }
}
