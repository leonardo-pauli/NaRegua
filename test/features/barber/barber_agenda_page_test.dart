import 'dart:async';

import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_service_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/appointment_repository.dart';
import 'package:barber_flow/features/barber/domain/usecases/create_appointment.dart';
import 'package:barber_flow/features/barber/domain/usecases/reschedule_appointment.dart';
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
  AppointmentEntity? createdAppointment;
  String? rescheduledAppointmentId;
  DateTime? rescheduledDate;
  String? rescheduledTime;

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
  }) async {
    rescheduledAppointmentId = appointmentId;
    rescheduledDate = newDate;
    rescheduledTime = newTime;
    return const Right(null);
  }

  @override
  FutureEither<void> createAppointment(AppointmentEntity appointment) async {
    createdAppointment = appointment;
    return const Right(null);
  }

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
      CreateAppointment(repo),
      RescheduleAppointment(repo),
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

  testWidgets('BarberAgendaPage creates a manual appointment via Novo encaixe sheet', (
    tester,
  ) async {
    final repo = _FakeAppointmentRepository();
    final bloc = BarberAgendaBloc(
      WatchBarberAppointments(repo),
      UpdateAppointmentStatus(repo),
      CreateAppointment(repo),
      RescheduleAppointment(repo),
    );
    addTearDown(() {
      bloc.close();
      repo.dispose();
    });

    final profile = BarberProfileEntity(
      id: 'shop-1',
      ownerId: 'owner-1',
      name: 'Dom Bigode',
      workingHours: DayWorkingHours.defaultSchedule(),
      services: const [
        ShopServiceEntity(
          id: 's1',
          name: 'Corte Degradê',
          price: 45,
          durationMinutes: 35,
        ),
      ],
    );

    bloc.add(const WatchBarberAgendaEvent('shop-1'));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BlocProvider.value(
          value: bloc,
          child: BarberAgendaPage(barberShopId: 'shop-1', profile: profile),
        ),
      ),
    );

    repo.controller.add(const []);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Novo encaixe'));
    await tester.pumpAndSettle();

    expect(find.text('Novo Agendamento Manual'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ex: João Silva'),
      'Rafael Costa',
    );
    await tester.ensureVisible(find.text('Criar Agendamento'));
    await tester.tap(find.text('Criar Agendamento'));
    await tester.pumpAndSettle();

    expect(repo.createdAppointment, isNotNull);
    expect(repo.createdAppointment!.clientName, 'Rafael Costa');
    expect(repo.createdAppointment!.servicesSummary, 'Corte Degradê');
    expect(repo.createdAppointment!.totalPrice, 45);
    expect(repo.createdAppointment!.totalDurationMinutes, 35);
    expect(repo.createdAppointment!.status, BookingStatus.confirmed);
  });

  testWidgets('BarberAgendaPage shows WhatsApp action and reschedules via card', (
    tester,
  ) async {
    final repo = _FakeAppointmentRepository();
    final bloc = BarberAgendaBloc(
      WatchBarberAppointments(repo),
      UpdateAppointmentStatus(repo),
      CreateAppointment(repo),
      RescheduleAppointment(repo),
    );
    addTearDown(() {
      bloc.close();
      repo.dispose();
    });

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    bloc.add(const WatchBarberAgendaEvent('shop-1'));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BlocProvider.value(
          value: bloc,
          child: const BarberAgendaPage(barberShopId: 'shop-1'),
        ),
      ),
    );

    repo.controller.add([
      AppointmentEntity(
        id: 'a-reschedule',
        barberShopId: 'shop-1',
        barberShopName: 'Dom Bigode',
        clientId: 'c1',
        clientName: 'Bruno Alves',
        clientPhone: '+5511999998888',
        servicesSummary: 'Corte Degradê',
        totalPrice: 45,
        totalDurationMinutes: 30,
        scheduledDate: today,
        scheduledTime: '15:00',
        status: BookingStatus.confirmed,
      ),
    ]);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Falar no WhatsApp'), findsOneWidget);
    expect(find.byTooltip('Remarcar horário'), findsOneWidget);

    await tester.tap(find.byTooltip('Remarcar horário'));
    await tester.pumpAndSettle();

    expect(find.text('Remarcar Atendimento'), findsOneWidget);

    await tester.tap(find.text('Amanhã'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirmar Novo Horário'));
    await tester.pumpAndSettle();

    expect(repo.rescheduledAppointmentId, 'a-reschedule');
    expect(repo.rescheduledDate, tomorrow);
    expect(repo.rescheduledTime, '15:00');
  });
}
