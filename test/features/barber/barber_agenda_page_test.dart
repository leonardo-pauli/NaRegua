import 'dart:async';

import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/appointment_repository.dart';
import 'package:barber_flow/features/barber/domain/usecases/update_appointment_status.dart';
import 'package:barber_flow/features/barber/domain/usecases/watch_barber_appointments.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_event.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_agenda_page.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeAppointmentRepository implements AppointmentRepository {
  final controller = StreamController<List<AppointmentEntity>>.broadcast();
  BookingStatus? lastStatus;

  @override
  Stream<List<AppointmentEntity>> watchBarberAppointments(
    String barberShopId,
  ) => controller.stream;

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
    lastStatus = status;
    return const Right(null);
  }

  void dispose() => controller.close();
}

void main() {
  testWidgets('BarberAgendaPage displays active clients and handles confirm/cancel', (
    tester,
  ) async {
    final repo = _FakeAppointmentRepository();
    final bloc = BarberAgendaBloc(
      WatchBarberAppointments(repo),
      UpdateAppointmentStatus(repo),
    );
    addTearDown(() {
      bloc.close();
      repo.dispose();
    });

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    bloc.add(const WatchBarberAgendaEvent('shop-1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: bloc,
          child: const BarberAgendaPage(barberShopId: 'shop-1'),
        ),
      ),
    );

    repo.controller.add([
      AppointmentEntity(
        id: 'a1',
        barberShopId: 'shop-1',
        barberShopName: 'Dom Bigode',
        clientId: 'c1',
        clientName: 'Marcos Pereira',
        servicesSummary: 'Corte + Barba',
        totalPrice: 70,
        totalDurationMinutes: 50,
        scheduledDate: today,
        scheduledTime: '15:00',
        status: BookingStatus.pending,
      ),
    ]);

    await tester.pumpAndSettle();

    expect(find.text('Marcos Pereira'), findsOneWidget);
    expect(find.text('Confirmar'), findsOneWidget);

    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(repo.lastStatus, BookingStatus.confirmed);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Cancelar agendamento?'), findsOneWidget);

    await tester.tap(find.text('Cancelar agendamento'));
    await tester.pumpAndSettle();
    expect(repo.lastStatus, BookingStatus.cancelled);
  });
}
