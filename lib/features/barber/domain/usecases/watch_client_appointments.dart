import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/appointment_repository.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class WatchClientAppointments {
  final AppointmentRepository _repository;

  WatchClientAppointments(this._repository);

  Stream<List<AppointmentEntity>> call(String clientId) {
    return _repository.watchClientAppointments(clientId);
  }
}
