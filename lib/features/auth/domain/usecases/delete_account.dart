import 'package:barber_flow/core/usecases/usecase.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:injectable/injectable.dart';

class DeleteAccountParams {
  final String? password;

  const DeleteAccountParams({this.password});
}

@lazySingleton
class DeleteAccount implements UseCase<void, DeleteAccountParams> {
  final AuthRepository _repository;

  DeleteAccount(this._repository);

  @override
  FutureEither<void> call(DeleteAccountParams params) {
    return _repository.deleteAccount(password: params.password);
  }
}
