import 'package:barber_flow/core/usecases/usecase.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/repositories/appointment_repository.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class UpdateAppointmentStatus
    extends UseCase<void, UpdateAppointmentStatusParams> {
  final AppointmentRepository _repository;

  UpdateAppointmentStatus(this._repository);

  @override
  FutureEither<void> call(UpdateAppointmentStatusParams params) {
    return _repository.updateAppointmentStatus(
      appointmentId: params.appointmentId,
      status: params.status,
    );
  }
}

class UpdateAppointmentStatusParams {
  final String appointmentId;
  final BookingStatus status;

  const UpdateAppointmentStatusParams({
    required this.appointmentId,
    required this.status,
  });
}
