import 'package:bloc/bloc.dart';
import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/networking/firebase/firebase_auth_services.dart';
import 'package:fakahani/features/home/presentation/logic/home_cubit/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(
    this.firebaseAuthServices,
  ) : super(HomeInitial());
  final FirebaseAuthServices firebaseAuthServices;

  void logout() async {
    emit(HomeLoading());
    try {
      await firebaseAuthServices.logout();
      emit(LogoutSuccess());
    } catch (e) {
      emit(HomeError());
    }
  }

  /// Deletes the signed-in account. Guarded: with no signed-in user
  /// it fails cleanly instead of crashing on a null current user,
  /// and any auth error (e.g. Firebase requiring a recent sign-in
  /// before deletion) is reported as `false` so the UI can ask the
  /// user to sign in again and retry. On success the cached user
  /// data/token are cleared; the caller navigates to login.
  Future<bool> deleteAccount() async {
    if (!firebaseAuthServices.isLoggedIn()) {
      if (!isClosed) emit(DeleteAccountError());
      return false;
    }
    if (!isClosed) emit(HomeLoading());
    try {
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
