import 'package:barber_flow/core/usecases/usecase.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/barber_repository.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class ToggleShopOpenStatus
    extends UseCase<BarberProfileEntity, ToggleShopOpenStatusParams> {
  final BarberRepository _repository;

  ToggleShopOpenStatus(this._repository);

  @override
  FutureEither<BarberProfileEntity> call(ToggleShopOpenStatusParams params) {
    return _repository.toggleShopOpenStatus(
      ownerId: params.ownerId,
      isOpen: params.isOpen,
    );
  }
}

class ToggleShopOpenStatusParams {
  final String ownerId;
  final bool isOpen;

  const ToggleShopOpenStatusParams({
    required this.ownerId,
    required this.isOpen,
  });
}
