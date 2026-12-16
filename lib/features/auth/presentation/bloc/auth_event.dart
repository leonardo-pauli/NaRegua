import 'dart:async';

sealed class AuthEvent {
  const AuthEvent();
}

class SignInWithEmailEvent extends AuthEvent {
  final String email;
  final String password;

  const SignInWithEmailEvent({required this.email, required this.password});
}

class SignUpWithEmailEvent extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String? phoneNumber;
  final String role;

  const SignUpWithEmailEvent({
    required this.name,
    required this.email,
    required this.password,
    this.phoneNumber,
    this.role = 'client',
  });
}

class SignInWithGoogleEvent extends AuthEvent {
  const SignInWithGoogleEvent();
}

class ResetPasswordEvent extends AuthEvent {
  final String email;

  const ResetPasswordEvent({required this.email});
}

class UpdatePasswordEvent extends AuthEvent {
  final String newPassword;

  const UpdatePasswordEvent({required this.newPassword});
}

class CheckAuthStatusEvent extends AuthEvent {
  const CheckAuthStatusEvent();
}

class RefreshAuthUserEvent extends AuthEvent {
  final Completer<void>? completer;

  const RefreshAuthUserEvent({this.completer});
}

class SignOutEvent extends AuthEvent {
  const SignOutEvent();
}

class SignInWithPhoneEvent extends AuthEvent {
  final String phoneNumber;
  const SignInWithPhoneEvent({required this.phoneNumber});
}

class VerifyOtpEvent extends AuthEvent {
  final String verificationId;
  final String smsCode;
  const VerifyOtpEvent({required this.verificationId, required this.smsCode});
}

class OtpSentEvent extends AuthEvent {
  final String verificationId;
  const OtpSentEvent({required this.verificationId});
}

class AuthErrorEvent extends AuthEvent {
  final String message;
  const AuthErrorEvent({required this.message});
}

class UpdatePhoneNumberEvent extends AuthEvent {
  final String verificationId;
  final String smsCode;
  final String newPhoneNumber;

  const UpdatePhoneNumberEvent({
    required this.verificationId,
    required this.smsCode,
    required this.newPhoneNumber,
  });
}

class UpdateProfileEvent extends AuthEvent {
  final String? name;
  final String? photoUrl;

  const UpdateProfileEvent({
    this.name,
    this.photoUrl,
  });
}

class DeleteAccountEvent extends AuthEvent {
  final String? password;

  const DeleteAccountEvent({this.password});
}
