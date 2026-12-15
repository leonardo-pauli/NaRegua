import 'dart:async';

import 'package:barber_flow/core/services/notification_service.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/usecases/create_appointment.dart';
import 'package:barber_flow/features/barber/domain/usecases/reschedule_appointment.dart';
import 'package:barber_flow/features/barber/domain/usecases/update_appointment_status.dart';
import 'package:barber_flow/features/barber/domain/usecases/watch_barber_appointments.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_state.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class BarberAgendaBloc extends Bloc<BarberAgendaEvent, BarberAgendaState> {
  final WatchBarberAppointments _watchBarberAppointments;
  final UpdateAppointmentStatus _updateAppointmentStatus;
  final CreateAppointment _createAppointment;
  final RescheduleAppointment _rescheduleAppointment;

  StreamSubscription<List<AppointmentEntity>>? _appointmentsSub;
  Timer? _statusSyncTimer;
  String? _activeShopId;
  List<AppointmentEntity> _rawAppointments = const [];
  final Map<String, BookingStatus> _syncedAutoStatuses = {};

  @visibleForTesting
  DateTime Function() clock = DateTime.now;

  BarberAgendaBloc(
    this._watchBarberAppointments,
    this._updateAppointmentStatus,
    this._createAppointment,
    this._rescheduleAppointment,
  ) : super(const BarberAgendaInitial()) {
    on<WatchBarberAgendaEvent>(_onWatchAgenda);
    on<RefreshBarberAgendaEvent>(_onRefreshAgenda);
    on<AgendaAppointmentsUpdatedEvent>(_onAppointmentsUpdated);
    on<SyncAgendaTimeStatusesEvent>(_onSyncTimeStatuses);
    on<AgendaStreamErrorEvent>(_onStreamError);
    on<ChangeAgendaDateFilterEvent>(_onChangeFilter);
    on<UpdateAppointmentStatusEvent>(_onUpdateStatus);
    on<CreateManualAppointmentEvent>(_onCreateManualAppointment);
    on<RescheduleAppointmentEvent>(_onRescheduleAppointment);
  }

  Future<void> refresh({String? barberShopId}) {
    final completer = Completer<void>();
    add(
      RefreshBarberAgendaEvent(
        barberShopId: barberShopId,
        completer: completer,
      ),
    );
    return completer.future.timeout(
      const Duration(seconds: 4),
      onTimeout: () {},
    );
  }

  void _subscribeToShop(
    String barberShopId, {
    Completer<void>? completer,
  }) {
    _activeShopId = barberShopId;
    _appointmentsSub?.cancel();

    void finish() {
      if (completer != null && !completer.isCompleted) {
        completer.complete();
      }
    }

    _appointmentsSub = _watchBarberAppointments(barberShopId).listen(
      (appointments) {
        if (!isClosed) {
          add(AgendaAppointmentsUpdatedEvent(appointments));
        }
        finish();
      },
      onError: (Object error) {
        if (!isClosed) {
          add(AgendaStreamErrorEvent(error));
        }
        finish();
      },
    );
  }

  Future<void> _onWatchAgenda(
    WatchBarberAgendaEvent event,
    Emitter<BarberAgendaState> emit,
  ) async {
    emit(const BarberAgendaLoading());
    _startStatusSyncTimer();
    _subscribeToShop(event.barberShopId);
  }

  bool get _isWidgetTestBinding {
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains('Test');
    } catch (_) {
      return false;
    }
  }

  void _startStatusSyncTimer() {
    if (_isWidgetTestBinding) return;
    _statusSyncTimer?.cancel();
    _statusSyncTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!isClosed && _rawAppointments.isNotEmpty) {
        add(const SyncAgendaTimeStatusesEvent());
      }
    });
  }

  List<AppointmentEntity> _applyAutomaticTimeStatuses(
    List<AppointmentEntity> raw,
    DateTime now,
  ) {
    return raw.map((appt) {
      final resolved = appt.effectiveStatus(now);
      if (resolved != appt.status) {
        if (_syncedAutoStatuses[appt.id] != resolved) {
          _syncedAutoStatuses[appt.id] = resolved;
          unawaited(
            _updateAppointmentStatus(
              UpdateAppointmentStatusParams(
                appointmentId: appt.id,
                status: resolved,
              ),
            ),
          );
        }
        return appt.copyWith(status: resolved);
      }
      return appt;
    }).toList();
  }

  Future<void> _onRefreshAgenda(
    RefreshBarberAgendaEvent event,
    Emitter<BarberAgendaState> emit,
  ) async {
    final shopId = event.barberShopId ?? _activeShopId;
    if (shopId == null || shopId.isEmpty) {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
      return;
    }

    if (state is BarberAgendaLoaded && _rawAppointments.isNotEmpty) {
      final now = clock();
      final resolved = _applyAutomaticTimeStatuses(_rawAppointments, now);
      emit(
        (state as BarberAgendaLoaded).copyWith(
          allAppointments: resolved,
          referenceDate: now,
        ),
      );
    } else if (state is! BarberAgendaLoaded) {
      emit(const BarberAgendaLoading());
    }
    _subscribeToShop(shopId, completer: event.completer);
  }

  void _onSyncTimeStatuses(
    SyncAgendaTimeStatusesEvent event,
    Emitter<BarberAgendaState> emit,
  ) {
    final current = state;
    if (current is! BarberAgendaLoaded || _rawAppointments.isEmpty) return;
    final now = clock();
    final resolved = _applyAutomaticTimeStatuses(_rawAppointments, now);
    emit(current.copyWith(allAppointments: resolved, referenceDate: now));
  }

  void _onAppointmentsUpdated(
    AgendaAppointmentsUpdatedEvent event,
    Emitter<BarberAgendaState> emit,
  ) {
    _rawAppointments = event.appointments;
    final now = clock();
    final resolvedAppointments = _applyAutomaticTimeStatuses(
      event.appointments,
      now,
    );
    unawaited(
      NotificationService.instance.syncBarberPendingNotifications(
        resolvedAppointments,
        now: now,
      ),
    );
    final current = state;
    final currentFilter = current is BarberAgendaLoaded
        ? current.dateFilter
        : AgendaDateFilter.today;
    final updatingId = current is BarberAgendaLoaded
        ? current.updatingAppointmentId
        : null;
    final isCreating =
        current is BarberAgendaLoaded ? current.isCreating : false;

    emit(
      BarberAgendaLoaded(
        allAppointments: resolvedAppointments,
        dateFilter: currentFilter,
        updatingAppointmentId: updatingId,
        isCreating: isCreating,
        referenceDate: now,
      ),
    );
  }

  void _onStreamError(
    AgendaStreamErrorEvent event,
    Emitter<BarberAgendaState> emit,
  ) {
    emit(
      BarberAgendaError(
        'Não foi possível carregar a agenda: ${event.error}',
      ),
    );
  }

  @override
  Future<void> close() {
    _statusSyncTimer?.cancel();
    _appointmentsSub?.cancel();
    return super.close();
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
