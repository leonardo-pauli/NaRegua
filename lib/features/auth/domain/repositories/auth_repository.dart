import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  FutureEither<UserEntity> signInWithGoogle();
  FutureEither<UserEntity> signInWithEmail(String email, String password);
  FutureEither<UserEntity> signUpWithEmail(
    String name,
    String email,
    String password, {
    String? phoneNumber,
    String role = 'client',
  });
  FutureEither<void> resetPassword(String email);
  FutureEither<void> updatePassword(String newPassword);
  FutureEither<UserEntity?> getCurrentUser();
  FutureEither<void> signOut();

  FutureEither<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onVerificationFailed,
  });
  FutureEither<UserEntity> verifyOtp(String verificationId, String smsCode);
  FutureEither<UserEntity> updatePhoneNumber({
    required String verificationId,
    required String smsCode,
    required String newPhoneNumber,
  });
  FutureEither<UserEntity> updateProfile({
    String? name,
    String? photoUrl,
  });
  FutureEither<void> deleteAccount({String? password});
}
