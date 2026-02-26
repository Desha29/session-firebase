import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:note_app/features/auth/presentation/cubit/auth_state.dart';

import '../../data/services/auth_services.dart';

/// Cubit that handles authentication logic.
class AuthCubit extends Cubit<AuthState> {
  final AuthServices _authServices;

  AuthCubit(this._authServices) : super(AuthInitial());

  Future<void> signUp({required String email, required String password}) async {
    emit(AuthLoading());
    try {
      final userCredential = await _authServices.signUp(
        email: email,
        password: password,
      );
      final user = userCredential?.user;
      emit(AuthAuthenticated(uid: user!.uid, email: email));
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        emit(AuthError(message: 'The password provided is too weak.'));
      } else if (e.code == 'email-already-in-use') {
        emit(AuthError(message: 'The account already exists for that email.'));
      }
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  /// Sign in an existing user.
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final userCredential = await _authServices.signIn(
        email: email,
        password: password,
      );
      final user = userCredential?.user;
      if (user == null) {
        emit(AuthError(message: 'No user found for that email.'));
        return;
      };
      emit(AuthAuthenticated(uid: user.uid, email: email));
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        emit(AuthError(message: 'No user found for that email.'));
      } else if (e.code == 'wrong-password') {
        emit(AuthError(message: 'Wrong password provided for that user.'));
      }
    }
  }

  /// Sign out.
  Future<void> signOut() async {}
  

}
