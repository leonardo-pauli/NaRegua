import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/barber_repository.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class WatchMyBarberShop {
  final BarberRepository _repository;

  WatchMyBarberShop(this._repository);

  Stream<BarberProfileEntity?> call(String ownerId) {
    return _repository.watchMyBarberShop(ownerId);
  }
}
