import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_event.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:equatable/equatable.dart';

sealed class BarberAgendaState extends Equatable {
  const BarberAgendaState();

  @override
  List<Object?> get props => [];
}

class BarberAgendaInitial extends BarberAgendaState {
  const BarberAgendaInitial();
}

class BarberAgendaLoading extends BarberAgendaState {
  const BarberAgendaLoading();
}

class BarberAgendaLoaded extends BarberAgendaState {
  final List<AppointmentEntity> allAppointments;
  final AgendaDateFilter dateFilter;
  final String? updatingAppointmentId;
  final bool isCreating;
  final String? actionError;
  final String? actionSuccessMessage;
  final DateTime referenceDate;

  BarberAgendaLoaded({
    required this.allAppointments,
    this.dateFilter = AgendaDateFilter.today,
    this.updatingAppointmentId,
    this.isCreating = false,
    this.actionError,
    this.actionSuccessMessage,
    DateTime? referenceDate,
  }) : referenceDate = referenceDate ?? DateTime.now();

  List<AppointmentEntity> get todayAppointments => allAppointments
      .where((a) => a.isScheduledOn(referenceDate))
      .toList();

  List<AppointmentEntity> get todayActiveAppointments =>
      todayAppointments.where((a) => a.isActive).toList();

  /// Next client expected in the chair today (excludes overdue unconfirmed
  /// appointments so expired requests never sit in "Próximo da cadeira").
  AppointmentEntity? get nextInChairAppointment {
    for (final a in todayActiveAppointments) {
      if (!a.isOverduePending(referenceDate)) return a;
    }
    return null;
  }

  /// Appointments that passed their scheduled time without barber confirmation.
  List<AppointmentEntity> get overduePendingAppointments =>
      allAppointments.where((a) => a.isOverduePending(referenceDate)).toList();

  int get pendingTodayCount => todayAppointments
      .where((a) => a.status == BookingStatus.pending)
      .length;

  int get confirmedTodayCount => todayAppointments
      .where((a) => a.status == BookingStatus.confirmed)
      .length;

  int get inProgressTodayCount => todayAppointments
      .where((a) => a.status == BookingStatus.inProgress)
      .length;

  int get completedTodayCount => todayAppointments
      .where((a) => a.status == BookingStatus.completed)
      .length;

  List<AppointmentEntity> get _filteredByDate {
    return switch (dateFilter) {
      AgendaDateFilter.today => todayAppointments,
      AgendaDateFilter.upcoming => allAppointments
          .where((a) => a.isUpcomingFrom(referenceDate))
          .toList(),
      AgendaDateFilter.all => allAppointments,
    };
  }

  List<AppointmentEntity> get activeAppointments =>
      _filteredByDate.where((a) => a.isActive).toList();

  List<AppointmentEntity> get historyAppointments =>
      _filteredByDate.where((a) => !a.isActive).toList().reversed.toList();

  BarberAgendaLoaded copyWith({
    List<AppointmentEntity>? allAppointments,
    AgendaDateFilter? dateFilter,
    String? updatingAppointmentId,
    bool clearUpdatingId = false,
    bool? isCreating,
    String? actionError,
    String? actionSuccessMessage,
    bool clearFeedback = false,
    DateTime? referenceDate,
  }) {
    return BarberAgendaLoaded(
      allAppointments: allAppointments ?? this.allAppointments,
      dateFilter: dateFilter ?? this.dateFilter,
      updatingAppointmentId: clearUpdatingId
          ? null
          : (updatingAppointmentId ?? this.updatingAppointmentId),
      isCreating: isCreating ?? this.isCreating,
      actionError: clearFeedback ? null : (actionError ?? this.actionError),
      actionSuccessMessage: clearFeedback
          ? null
          : (actionSuccessMessage ?? this.actionSuccessMessage),
      referenceDate: referenceDate ?? this.referenceDate,
    );
  }

  @override
  List<Object?> get props => [
    allAppointments,
    dateFilter,
    updatingAppointmentId,
    isCreating,
    actionError,
    actionSuccessMessage,
  ];
}

class BarberAgendaError extends BarberAgendaState {
  final String message;

  const BarberAgendaError(this.message);

  @override
  List<Object?> get props => [message];
}
