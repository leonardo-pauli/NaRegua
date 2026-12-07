import 'package:barber_flow/core/usecases/usecase.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/barber_repository.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class SaveBarberShop extends UseCase<BarberProfileEntity, BarberProfileEntity> {
  final BarberRepository _repository;

  SaveBarberShop(this._repository);

  @override
  FutureEither<BarberProfileEntity> call(BarberProfileEntity profile) {
    return _repository.saveBarberShop(profile);
  }
}
