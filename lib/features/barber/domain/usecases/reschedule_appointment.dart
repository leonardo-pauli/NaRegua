import 'package:barber_flow/core/usecases/usecase.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/repositories/appointment_repository.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class RescheduleAppointment
    extends UseCase<void, RescheduleAppointmentParams> {
  final AppointmentRepository _repository;

  RescheduleAppointment(this._repository);

  @override
  FutureEither<void> call(RescheduleAppointmentParams params) {
    return _repository.rescheduleAppointment(
      appointmentId: params.appointmentId,
      newDate: params.newDate,
      newTime: params.newTime,
    );
  }
}

class RescheduleAppointmentParams {
  final String appointmentId;
  final DateTime newDate;
  final String newTime;

  const RescheduleAppointmentParams({
    required this.appointmentId,
    required this.newDate,
    required this.newTime,
  });
}
