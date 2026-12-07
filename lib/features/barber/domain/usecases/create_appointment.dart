import 'package:barber_flow/core/usecases/usecase.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/appointment_repository.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class CreateAppointment extends UseCase<void, AppointmentEntity> {
  final AppointmentRepository _repository;

  CreateAppointment(this._repository);

  @override
  FutureEither<void> call(AppointmentEntity params) {
    return _repository.createAppointment(params);
  }
}
