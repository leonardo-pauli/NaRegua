import 'dart:async';

import 'package:barber_flow/core/usecases/usecase.dart';
import 'package:barber_flow/features/auth/domain/usecases/delete_account.dart';
import 'package:barber_flow/features/auth/domain/usecases/get_current_user.dart';
import 'package:barber_flow/features/auth/domain/usecases/reset_password.dart';
import 'package:barber_flow/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:barber_flow/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:barber_flow/features/auth/domain/usecases/sign_in_with_phone.dart';
import 'package:barber_flow/features/auth/domain/usecases/verify_otp.dart';
import 'package:barber_flow/features/auth/domain/usecases/sign_out.dart' as uc;
import 'package:barber_flow/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:barber_flow/features/auth/domain/usecases/update_password.dart';
import 'package:barber_flow/features/auth/domain/usecases/update_phone_number.dart';
import 'package:barber_flow/features/auth/domain/usecases/update_profile.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInWithEmail _signInWithEmail;
  final SignUpWithEmail _signUpWithEmail;
  final SignInWithGoogle _signInWithGoogle;
  final SignInWithPhone _signInWithPhone;
  final VerifyOtp _verifyOtp;
  final UpdatePhoneNumber _updatePhoneNumber;
  final UpdateProfile _updateProfile;
  final ResetPassword _resetPassword;
  final UpdatePassword _updatePassword;
  final GetCurrentUser _getCurrentUser;
  final uc.SignOut _signOut;
  final DeleteAccount? _deleteAccount;

  AuthBloc(
    this._signInWithEmail,
    this._signUpWithEmail,
    this._signInWithGoogle,
    this._signInWithPhone,
    this._verifyOtp,
    this._updatePhoneNumber,
    this._updateProfile,
    this._resetPassword,
    this._updatePassword,
    this._getCurrentUser,
    this._signOut, [
    this._deleteAccount,
  ]) : super(const AuthInitial()) {
    on<SignInWithEmailEvent>(_onSignInWithEmail);
    on<SignUpWithEmailEvent>(_onSignUpWithEmail);
    on<SignInWithGoogleEvent>(_onSignInWithGoogle);
    on<SignInWithPhoneEvent>(_onSignInWithPhone);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<UpdatePhoneNumberEvent>(_onUpdatePhoneNumber);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<OtpSentEvent>(_onOtpSent);
    on<AuthErrorEvent>(_onAuthError);
    on<ResetPasswordEvent>(_onResetPassword);
    on<UpdatePasswordEvent>(_onUpdatePassword);
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<RefreshAuthUserEvent>(_onRefreshAuthUser);
    on<SignOutEvent>(_onSignOut);
    on<DeleteAccountEvent>(_onDeleteAccount);
  }

  Future<void> refreshUser() {
    final completer = Completer<void>();
    add(RefreshAuthUserEvent(completer: completer));
    return completer.future.timeout(
      const Duration(seconds: 4),
      onTimeout: () {},
    );
  }

  Future<void> _onSignInWithEmail(
    SignInWithEmailEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _signInWithEmail(
      SignInWithEmailParams(email: event.email, password: event.password),
    );

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }

  Future<void> _onSignUpWithEmail(
    SignUpWithEmailEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _signUpWithEmail(
      SignUpWithEmailParams(
        name: event.name,
        email: event.email,
        password: event.password,
        phoneNumber: event.phoneNumber,
        role: event.role,
      ),
    );

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }

  Future<void> _onSignInWithGoogle(
    SignInWithGoogleEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _signInWithGoogle(const NoParams());

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }

  Future<void> _onResetPassword(
    ResetPasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _resetPassword(
      ResetPasswordParams(email: event.email),
    );

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const PasswordResetSent()),
    );
  }

  Future<void> _onUpdatePassword(
    UpdatePasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _updatePassword(
      UpdatePasswordParams(newPassword: event.newPassword),
    );

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const PasswordUpdated()),
    );
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _getCurrentUser(const NoParams());

    result.fold(
      (failure) => emit(const AuthUnauthenticated()),
      (user) => user != null
          ? emit(AuthSuccess(user))
          : emit(const AuthUnauthenticated()),
    );
  }

  Future<void> _onRefreshAuthUser(
    RefreshAuthUserEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final result = await _getCurrentUser(const NoParams());
      result.fold(
        (_) {},
        (user) {
          if (user != null) {
            emit(AuthSuccess(user));
          } else {
            emit(const AuthUnauthenticated());
          }
        },
      );
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }

  Future<void> _onSignOut(SignOutEvent event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());

    final result = await _signOut(const NoParams());

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const AuthUnauthenticated()),
    );
  }

  Future<void> _onDeleteAccount(
    DeleteAccountEvent event,
    Emitter<AuthState> emit,
  ) async {
    final deleteAccount = _deleteAccount;
    if (deleteAccount == null) {
      emit(const AuthError('Exclusão de conta indisponível no momento.'));
      return;
    }

    emit(const AuthLoading());
    final result = await deleteAccount(
      DeleteAccountParams(password: event.password),
    );

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const AuthAccountDeleted()),
    );
  }

  Future<void> _onSignInWithPhone(
    SignInWithPhoneEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _signInWithPhone(
      SignInWithPhoneParams(
        phoneNumber: event.phoneNumber,
        onCodeSent: (verificationId) {
          add(OtpSentEvent(verificationId: verificationId));
        },
        onVerificationFailed: (error) {
          add(AuthErrorEvent(message: error));
        },
      ),
    );

    result.fold((failure) => emit(AuthError(failure.message)), (_) {});
  }

  Future<void> _onVerifyOtp(
    VerifyOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _verifyOtp(
      VerifyOtpParams(
        verificationId: event.verificationId,
        smsCode: event.smsCode,
      ),
    );

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }

  void _onOtpSent(OtpSentEvent event, Emitter<AuthState> emit) {
    emit(AuthOtpSent(event.verificationId));
  }

  Future<void> _onUpdatePhoneNumber(
    UpdatePhoneNumberEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _updatePhoneNumber(
      UpdatePhoneNumberParams(
        verificationId: event.verificationId,
        smsCode: event.smsCode,
        newPhoneNumber: event.newPhoneNumber,
      ),
    );

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthProfileUpdated(user)),
    );
  }

  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _updateProfile(
      UpdateProfileParams(
        name: event.name,
        photoUrl: event.photoUrl,
      ),
    );

    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(AuthProfileUpdated(user)),
    );
  }

  void _onAuthError(AuthErrorEvent event, Emitter<AuthState> emit) {
    emit(AuthError(event.message));
  }
}
