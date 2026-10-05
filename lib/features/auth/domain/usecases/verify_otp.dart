import 'package:barber_flow/core/error/failures.dart';
import 'package:barber_flow/core/usecases/usecase.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/auth/domain/entities/user_entity.dart';
import 'package:barber_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

class VerifyOtpParams {
  final String verificationId;
  final String smsCode;

  VerifyOtpParams({required this.verificationId, required this.smsCode});
}

@lazySingleton
class VerifyOtp implements UseCase<UserEntity, VerifyOtpParams> {
  final AuthRepository _repository;

  VerifyOtp(this._repository);

  @override
  FutureEither<UserEntity> call(VerifyOtpParams params) async {
    return await _repository.verifyOtp(params.verificationId, params.smsCode);
  }
}
