import 'package:barber_flow/core/usecases/usecase.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/auth/domain/entities/user_entity.dart';
import 'package:barber_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:injectable/injectable.dart';

class UpdatePhoneNumberParams {
  final String verificationId;
  final String smsCode;
  final String newPhoneNumber;

  const UpdatePhoneNumberParams({
    required this.verificationId,
    required this.smsCode,
    required this.newPhoneNumber,
  });
}

@lazySingleton
class UpdatePhoneNumber implements UseCase<UserEntity, UpdatePhoneNumberParams> {
  final AuthRepository _repository;

  UpdatePhoneNumber(this._repository);

  @override
  FutureEither<UserEntity> call(UpdatePhoneNumberParams params) {
    return _repository.updatePhoneNumber(
      verificationId: params.verificationId,
      smsCode: params.smsCode,
      newPhoneNumber: params.newPhoneNumber,
    );
  }
}
