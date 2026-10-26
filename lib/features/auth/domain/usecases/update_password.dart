import 'package:barber_flow/core/usecases/usecase.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class UpdatePassword extends UseCase<void, UpdatePasswordParams> {
  final AuthRepository _repository;

  UpdatePassword(this._repository);

  @override
  FutureEither<void> call(UpdatePasswordParams params) {
    return _repository.updatePassword(params.newPassword);
  }
}

class UpdatePasswordParams {
  final String newPassword;

  const UpdatePasswordParams({required this.newPassword});
}
