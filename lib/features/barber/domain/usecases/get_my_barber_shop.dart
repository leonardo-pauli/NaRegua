import 'package:barber_flow/core/usecases/usecase.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/barber_repository.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class GetMyBarberShop extends UseCase<BarberProfileEntity?, String> {
  final BarberRepository _repository;

  GetMyBarberShop(this._repository);

  @override
  FutureEither<BarberProfileEntity?> call(String ownerId) {
    return _repository.getMyBarberShop(ownerId);
  }
}
