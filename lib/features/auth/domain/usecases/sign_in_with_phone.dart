import 'package:barber_flow/core/error/failures.dart';
import 'package:barber_flow/core/usecases/usecase.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

class SignInWithPhoneParams {
  final String phoneNumber;
  final Function(String) onCodeSent;
  final Function(String) onVerificationFailed;

  SignInWithPhoneParams({
    required this.phoneNumber,
    required this.onCodeSent,
    required this.onVerificationFailed,
  });
}

@lazySingleton
class SignInWithPhone implements UseCase<void, SignInWithPhoneParams> {
  final AuthRepository _repository;

  SignInWithPhone(this._repository);

  @override
  FutureEither<void> call(SignInWithPhoneParams params) async {
    return await _repository.verifyPhoneNumber(
      phoneNumber: params.phoneNumber,
      onCodeSent: params.onCodeSent,
      onVerificationFailed: params.onVerificationFailed,
    );
  }
}
