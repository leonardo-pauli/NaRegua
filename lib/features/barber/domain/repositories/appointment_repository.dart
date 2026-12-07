import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';

abstract class AppointmentRepository {
  Stream<List<AppointmentEntity>> watchBarberAppointments(String barberShopId);
  FutureEither<void> createAppointment(AppointmentEntity appointment);
  FutureEither<void> updateAppointmentStatus({
    required String appointmentId,
    required BookingStatus status,
  });
}
