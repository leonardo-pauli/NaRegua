import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';

abstract class AppointmentRepository {
  Stream<List<AppointmentEntity>> watchBarberAppointments(String barberShopId);
  Stream<List<AppointmentEntity>> watchOccupiedSlots(String barberShopId);
  Stream<List<AppointmentEntity>> watchClientAppointments(String clientId);
  FutureEither<void> createAppointment(AppointmentEntity appointment);
  FutureEither<void> updateAppointmentStatus({
    required String appointmentId,
    required BookingStatus status,
  });
  FutureEither<void> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTime,
  });
}
