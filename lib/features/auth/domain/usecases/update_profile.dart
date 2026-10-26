import 'package:barber_flow/core/usecases/usecase.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/auth/domain/entities/user_entity.dart';
import 'package:barber_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:injectable/injectable.dart';

class UpdateProfileParams {
  final String? name;
  final String? photoUrl;

  const UpdateProfileParams({
    this.name,
    this.photoUrl,
  });
}

@lazySingleton
class UpdateProfile implements UseCase<UserEntity, UpdateProfileParams> {
  final AuthRepository _repository;

  UpdateProfile(this._repository);

  @override
  FutureEither<UserEntity> call(UpdateProfileParams params) {
    return _repository.updateProfile(
      name: params.name,
      photoUrl: params.photoUrl,
    );
  }
}
