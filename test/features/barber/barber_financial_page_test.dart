import 'dart:async';

import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/appointment_repository.dart';
import 'package:barber_flow/features/barber/domain/usecases/create_appointment.dart';
import 'package:barber_flow/features/barber/domain/usecases/reschedule_appointment.dart';
import 'package:barber_flow/features/barber/domain/usecases/update_appointment_status.dart';
import 'package:barber_flow/features/barber/domain/usecases/watch_barber_appointments.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_event.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_financial_page.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeAppointmentRepository implements AppointmentRepository {
  final controller = StreamController<List<AppointmentEntity>>.broadcast();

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
  }) async => const Right(null);

  void dispose() => controller.close();
}

void main() {
  testWidgets('BarberFinancialPage renders revenue metrics and switches period', (
    tester,
  ) async {
    final repo = _FakeAppointmentRepository();
    final bloc = BarberAgendaBloc(
      WatchBarberAppointments(repo),
      UpdateAppointmentStatus(repo),
      CreateAppointment(repo),
      RescheduleAppointment(repo),
    )..add(const WatchBarberAgendaEvent('shop-1'));
    addTearDown(() {
      bloc.close();
      repo.dispose();
    });

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final oldDate = today.subtract(const Duration(days: 40));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: bloc,
          child: const BarberFinancialPage(),
        ),
      ),
    );

    repo.controller.add([
      AppointmentEntity(
        id: '1',
        barberShopId: 'shop-1',
        barberShopName: 'Dom Bigode',
        clientId: 'c1',
        clientName: 'Rafael Costa',
        servicesSummary: 'Corte + Barba',
        totalPrice: 75.0,
        totalDurationMinutes: 50,
        scheduledDate: today,
        scheduledTime: '11:00',
        status: BookingStatus.completed,
      ),
      AppointmentEntity(
        id: '2',
        barberShopId: 'shop-1',
        barberShopName: 'Dom Bigode',
        clientId: 'c2',
        clientName: 'Bruno Lima',
        servicesSummary: 'Corte',
        totalPrice: 45.0,
        totalDurationMinutes: 30,
        scheduledDate: oldDate,
        scheduledTime: '14:00',
        status: BookingStatus.completed,
      ),
    ]);

    await tester.pumpAndSettle();

    expect(find.text('R\$ 75,00'), findsWidgets);

    await tester.tap(find.text('Tudo'));
    await tester.pumpAndSettle();

    expect(find.text('R\$ 120,00'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Rafael Costa'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Rafael Costa'), findsOneWidget);
    expect(find.text('Bruno Lima'), findsOneWidget);
  });
}
