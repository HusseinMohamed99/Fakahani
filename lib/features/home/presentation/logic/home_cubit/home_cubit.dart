import 'package:bloc/bloc.dart';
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
}

