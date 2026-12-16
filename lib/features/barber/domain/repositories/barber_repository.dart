import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';

abstract class BarberRepository {
  FutureEither<BarberProfileEntity?> getMyBarberShop(String ownerId);
  Stream<BarberProfileEntity?> watchMyBarberShop(String ownerId);
  FutureEither<BarberProfileEntity> saveBarberShop(BarberProfileEntity profile);
  FutureEither<BarberProfileEntity> toggleShopOpenStatus({
    required String ownerId,
    required bool isOpen,
  });
}
