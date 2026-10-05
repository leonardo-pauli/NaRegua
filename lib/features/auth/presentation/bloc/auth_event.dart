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

  const SignUpWithEmailEvent({
    required this.name,
    required this.email,
    required this.password,
  });
}

class SignInWithGoogleEvent extends AuthEvent {
  const SignInWithGoogleEvent();
}

class ResetPasswordEvent extends AuthEvent {
  final String email;

  const ResetPasswordEvent({required this.email});
}

class CheckAuthStatusEvent extends AuthEvent {
  const CheckAuthStatusEvent();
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
