import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/appointment_repository.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class WatchBarberAppointments {
  final AppointmentRepository _repository;

  WatchBarberAppointments(this._repository);

  Stream<List<AppointmentEntity>> call(String barberShopId) {
    return _repository.watchBarberAppointments(barberShopId);
  }
}
