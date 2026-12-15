import 'dart:async';

import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';

enum AgendaDateFilter {
  today,
  upcoming,
  all;

  String get label {
    return switch (this) {
      AgendaDateFilter.today => 'Hoje',
      AgendaDateFilter.upcoming => 'Próximos',
      AgendaDateFilter.all => 'Todos',
    };
  }
}

sealed class BarberAgendaEvent {
  const BarberAgendaEvent();
}

class WatchBarberAgendaEvent extends BarberAgendaEvent {
  final String barberShopId;

  const WatchBarberAgendaEvent(this.barberShopId);
}

class RefreshBarberAgendaEvent extends BarberAgendaEvent {
  final String? barberShopId;
  final Completer<void>? completer;

  const RefreshBarberAgendaEvent({this.barberShopId, this.completer});
}

class AgendaAppointmentsUpdatedEvent extends BarberAgendaEvent {
  final List<AppointmentEntity> appointments;

  const AgendaAppointmentsUpdatedEvent(this.appointments);
}

class AgendaStreamErrorEvent extends BarberAgendaEvent {
  final Object error;

  const AgendaStreamErrorEvent(this.error);
}

class ChangeAgendaDateFilterEvent extends BarberAgendaEvent {
  final AgendaDateFilter filter;

  const ChangeAgendaDateFilterEvent(this.filter);
}

class SyncAgendaTimeStatusesEvent extends BarberAgendaEvent {
  const SyncAgendaTimeStatusesEvent();
}

class UpdateAppointmentStatusEvent extends BarberAgendaEvent {
  final String appointmentId;
  final BookingStatus newStatus;

  const UpdateAppointmentStatusEvent({
    required this.appointmentId,
    required this.newStatus,
  });
}

class CreateManualAppointmentEvent extends BarberAgendaEvent {
  final AppointmentEntity appointment;

  const CreateManualAppointmentEvent(this.appointment);
}

class RescheduleAppointmentEvent extends BarberAgendaEvent {
  final String appointmentId;
  final DateTime newDate;
  final String newTime;

  const RescheduleAppointmentEvent({
    required this.appointmentId,
    required this.newDate,
    required this.newTime,
  });
}
