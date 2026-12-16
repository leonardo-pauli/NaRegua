import 'dart:async';

import 'package:barber_flow/core/error/failures.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/appointment_repository.dart';
import 'package:barber_flow/features/barber/domain/usecases/create_appointment.dart';
import 'package:barber_flow/features/barber/domain/usecases/reschedule_appointment.dart';
import 'package:barber_flow/features/barber/domain/usecases/update_appointment_status.dart';
import 'package:barber_flow/features/barber/domain/usecases/watch_barber_appointments.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_state.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeAppointmentRepository implements AppointmentRepository {
  final controller = StreamController<List<AppointmentEntity>>.broadcast();
  Failure? updateFailure;
  BookingStatus? lastUpdatedStatus;

  @override
  Stream<List<AppointmentEntity>> watchBarberAppointments(
    String barberShopId,
  ) => controller.stream;

  @override
  Stream<List<AppointmentEntity>> watchOccupiedSlots(String barberShopId) =>
      controller.stream;

  @override
  Stream<List<AppointmentEntity>> watchClientAppointments(String clientId) =>
      controller.stream;

  @override
  FutureEither<void> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTime,
  }) async => const Right(null);

  @override
  FutureEither<void> createAppointment(AppointmentEntity appointment) async =>
      const Right(null);

  @override
  FutureEither<void> updateAppointmentStatus({
    required String appointmentId,
    required BookingStatus status,
  }) async {
    if (updateFailure != null) return Left(updateFailure!);
    lastUpdatedStatus = status;
    return const Right(null);
  }

  void dispose() => controller.close();
}

AppointmentEntity _appt({
  required String id,
  required DateTime date,
  required BookingStatus status,
  String time = '10:00',
}) {
  return AppointmentEntity(
    id: id,
    barberShopId: 'shop-1',
    barberShopName: 'Dom Bigode',
    clientId: 'c1',
    clientName: 'Cliente $id',
    servicesSummary: 'Corte',
    totalPrice: 45,
    totalDurationMinutes: 30,
    scheduledDate: date,
    scheduledTime: time,
    status: status,
  );
}

void main() {
  late _FakeAppointmentRepository repo;
  late BarberAgendaBloc bloc;

  setUp(() {
    repo = _FakeAppointmentRepository();
    bloc = BarberAgendaBloc(
      WatchBarberAppointments(repo),
      UpdateAppointmentStatus(repo),
      CreateAppointment(repo),
      RescheduleAppointment(repo),
    );
  });

  tearDown(() {
    bloc.close();
    repo.dispose();
  });

  test('streams appointments, computes today counters, and filters by date', () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    bloc.clock = () => DateTime(today.year, today.month, today.day, 9, 30);

    bloc.add(const WatchBarberAgendaEvent('shop-1'));
    await Future<void>.delayed(Duration.zero);

    repo.controller.add([
      _appt(id: '1', date: today, status: BookingStatus.pending, time: '09:00'),
      _appt(id: '2', date: today, status: BookingStatus.confirmed, time: '10:00'),
      _appt(id: '3', date: today, status: BookingStatus.completed, time: '08:00'),
      _appt(id: '4', date: tomorrow, status: BookingStatus.pending, time: '11:00'),
    ]);

    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<BarberAgendaLoaded>()
            .having((s) => s.pendingTodayCount, 'pendingToday', 1)
            .having((s) => s.confirmedTodayCount, 'confirmedToday', 1)
            .having((s) => s.completedTodayCount, 'completedToday', 1)
            .having((s) => s.activeAppointments.length, 'today active', 2)
            .having((s) => s.historyAppointments.length, 'today history', 1),
      ),
    );

    bloc.add(const ChangeAgendaDateFilterEvent(AgendaDateFilter.upcoming));
    await expectLater(
      bloc.stream,
      emits(
        isA<BarberAgendaLoaded>()
            .having((s) => s.dateFilter, 'filter', AgendaDateFilter.upcoming)
            .having((s) => s.activeAppointments.length, 'upcoming active', 3),
      ),
    );
  });

  test('updates appointment status and emits success or error feedback', () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    bloc.add(const WatchBarberAgendaEvent('shop-1'));
    await Future<void>.delayed(Duration.zero);

    repo.controller.add([
      _appt(id: '1', date: today, status: BookingStatus.pending),
    ]);
    await expectLater(bloc.stream, emitsThrough(isA<BarberAgendaLoaded>()));

    bloc.add(
      const UpdateAppointmentStatusEvent(
        appointmentId: '1',
        newStatus: BookingStatus.confirmed,
      ),
    );

    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<BarberAgendaLoaded>().having(
          (s) => s.actionSuccessMessage,
          'success',
          'Agendamento confirmado!',
        ),
      ),
    );
    expect(repo.lastUpdatedStatus, BookingStatus.confirmed);

    repo.updateFailure = const ServerFailure('Erro ao atualizar');
    bloc.add(
      const UpdateAppointmentStatusEvent(
        appointmentId: '1',
        newStatus: BookingStatus.cancelled,
      ),
    );

    await expectLater(
      bloc.stream,
      emitsThrough(
        isA<BarberAgendaLoaded>().having(
          (s) => s.actionError,
          'error',
          'Erro ao atualizar',
        ),
      ),
    );
  });

  test(
    'automatically advances confirmed appointments to inProgress at start and completed after end',
    () async {
      final today = DateTime(2026, 12, 15);
      bloc.clock = () => DateTime(2026, 12, 15, 10, 10);

      bloc.add(const WatchBarberAgendaEvent('shop-1'));
      await Future<void>.delayed(Duration.zero);

      repo.controller.add([
        _appt(id: 'ongoing', date: today, status: BookingStatus.confirmed, time: '10:00'),
        _appt(id: 'finished', date: today, status: BookingStatus.confirmed, time: '09:00'),
      ]);

      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<BarberAgendaLoaded>()
              .having((s) => s.inProgressTodayCount, 'inProgress', 1)
              .having((s) => s.completedTodayCount, 'completed', 1)
              .having((s) => s.activeAppointments.length, 'active', 1)
              .having((s) => s.historyAppointments.length, 'history', 1),
        ),
      );

      // Advance clock past 10:30 and trigger time status sync
      bloc.clock = () => DateTime(2026, 12, 15, 10, 35);
      bloc.add(const SyncAgendaTimeStatusesEvent());

      await expectLater(
        bloc.stream,
        emitsThrough(
          isA<BarberAgendaLoaded>()
              .having((s) => s.inProgressTodayCount, 'inProgress after end', 0)
              .having((s) => s.completedTodayCount, 'completed after end', 2)
              .having((s) => s.activeAppointments.length, 'active after end', 0)
              .having((s) => s.historyAppointments.length, 'history after end', 2),
        ),
      );
      expect(repo.lastUpdatedStatus, BookingStatus.completed);
    },
  );
}
