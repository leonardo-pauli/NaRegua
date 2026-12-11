import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/usecases/create_appointment.dart';
import 'package:barber_flow/features/barber/domain/usecases/reschedule_appointment.dart';
import 'package:barber_flow/features/barber/domain/usecases/update_appointment_status.dart';
import 'package:barber_flow/features/barber/domain/usecases/watch_barber_appointments.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_state.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class BarberAgendaBloc extends Bloc<BarberAgendaEvent, BarberAgendaState> {
  final WatchBarberAppointments _watchBarberAppointments;
  final UpdateAppointmentStatus _updateAppointmentStatus;
  final CreateAppointment _createAppointment;
  final RescheduleAppointment _rescheduleAppointment;

  BarberAgendaBloc(
    this._watchBarberAppointments,
    this._updateAppointmentStatus,
    this._createAppointment,
    this._rescheduleAppointment,
  ) : super(const BarberAgendaInitial()) {
    on<WatchBarberAgendaEvent>(_onWatchAgenda);
    on<ChangeAgendaDateFilterEvent>(_onChangeFilter);
    on<UpdateAppointmentStatusEvent>(_onUpdateStatus);
    on<CreateManualAppointmentEvent>(_onCreateManualAppointment);
    on<RescheduleAppointmentEvent>(_onRescheduleAppointment);
  }

  Future<void> _onWatchAgenda(
    WatchBarberAgendaEvent event,
    Emitter<BarberAgendaState> emit,
  ) async {
    emit(const BarberAgendaLoading());

    await emit.forEach<List<AppointmentEntity>>(
      _watchBarberAppointments(event.barberShopId),
      onData: (appointments) {
        final current = state;
        final currentFilter = current is BarberAgendaLoaded
            ? current.dateFilter
            : AgendaDateFilter.today;
        final updatingId = current is BarberAgendaLoaded
            ? current.updatingAppointmentId
            : null;
        final isCreating =
            current is BarberAgendaLoaded ? current.isCreating : false;

        return BarberAgendaLoaded(
          allAppointments: appointments,
          dateFilter: currentFilter,
          updatingAppointmentId: updatingId,
          isCreating: isCreating,
        );
      },
      onError: (error, _) => BarberAgendaError(
        'Não foi possível carregar a agenda: $error',
      ),
    );
  }

  void _onChangeFilter(
    ChangeAgendaDateFilterEvent event,
    Emitter<BarberAgendaState> emit,
  ) {
    final current = state;
    if (current is! BarberAgendaLoaded) return;
    emit(current.copyWith(dateFilter: event.filter, clearFeedback: true));
  }

  Future<void> _onUpdateStatus(
    UpdateAppointmentStatusEvent event,
    Emitter<BarberAgendaState> emit,
  ) async {
    final current = state;
    if (current is! BarberAgendaLoaded) return;

    emit(
      current.copyWith(
        updatingAppointmentId: event.appointmentId,
        clearFeedback: true,
      ),
    );

    final result = await _updateAppointmentStatus(
      UpdateAppointmentStatusParams(
        appointmentId: event.appointmentId,
        status: event.newStatus,
      ),
    );

    final latest = state;
    if (latest is! BarberAgendaLoaded) return;

    result.fold(
      (failure) => emit(
        latest.copyWith(
          clearUpdatingId: true,
          actionError: failure.message,
        ),
      ),
      (_) => emit(
        latest.copyWith(
          clearUpdatingId: true,
          actionSuccessMessage: _successMessageFor(event.newStatus),
        ),
      ),
    );
  }

  Future<void> _onCreateManualAppointment(
    CreateManualAppointmentEvent event,
    Emitter<BarberAgendaState> emit,
  ) async {
    final current = state;
    if (current is BarberAgendaLoaded) {
      emit(current.copyWith(isCreating: true, clearFeedback: true));
    }

    final result = await _createAppointment(event.appointment);

    final latest = state;
    if (latest is! BarberAgendaLoaded) return;

    result.fold(
      (failure) => emit(
        latest.copyWith(isCreating: false, actionError: failure.message),
      ),
      (_) => emit(
        latest.copyWith(
          isCreating: false,
          actionSuccessMessage: 'Agendamento manual criado!',
        ),
      ),
    );
  }

  Future<void> _onRescheduleAppointment(
    RescheduleAppointmentEvent event,
    Emitter<BarberAgendaState> emit,
  ) async {
    final current = state;
    if (current is! BarberAgendaLoaded) return;

    emit(
      current.copyWith(
        updatingAppointmentId: event.appointmentId,
        clearFeedback: true,
      ),
    );

    final result = await _rescheduleAppointment(
      RescheduleAppointmentParams(
        appointmentId: event.appointmentId,
        newDate: event.newDate,
        newTime: event.newTime,
      ),
    );

    final latest = state;
    if (latest is! BarberAgendaLoaded) return;

    result.fold(
      (failure) => emit(
        latest.copyWith(
          clearUpdatingId: true,
          actionError: failure.message,
        ),
      ),
      (_) => emit(
        latest.copyWith(
          clearUpdatingId: true,
          actionSuccessMessage: 'Agendamento remarcado!',
        ),
      ),
    );
  }

  String _successMessageFor(BookingStatus status) {
    return switch (status) {
      BookingStatus.confirmed => 'Agendamento confirmado!',
      BookingStatus.inProgress => 'Atendimento iniciado!',
      BookingStatus.completed => 'Atendimento concluído!',
      BookingStatus.cancelled => 'Agendamento cancelado.',
      BookingStatus.noShow => 'Marcado como não compareceu (No-show).',
      BookingStatus.pending => 'Status atualizado.',
    };
  }
}
