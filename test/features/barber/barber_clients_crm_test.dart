import 'dart:async';

import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_client_summary.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/appointment_repository.dart';
import 'package:barber_flow/features/barber/domain/repositories/barber_repository.dart';
import 'package:barber_flow/features/barber/domain/usecases/create_appointment.dart';
import 'package:barber_flow/features/barber/domain/usecases/get_my_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/reschedule_appointment.dart';
import 'package:barber_flow/features/barber/domain/usecases/save_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/toggle_shop_open_status.dart';
import 'package:barber_flow/features/barber/domain/usecases/update_appointment_status.dart';
import 'package:barber_flow/features/barber/domain/usecases/watch_barber_appointments.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_clients_page.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeAppointmentRepo implements AppointmentRepository {
  final controller = StreamController<List<AppointmentEntity>>.broadcast();

  @override
  Stream<List<AppointmentEntity>> watchBarberAppointments(String id) =>
      controller.stream;

  @override
  Stream<List<AppointmentEntity>> watchOccupiedSlots(String id) =>
      controller.stream;

  @override
  Stream<List<AppointmentEntity>> watchClientAppointments(String id) =>
      controller.stream;

  @override
  FutureEither<void> createAppointment(AppointmentEntity appointment) async =>
      const Right(null);

  @override
  FutureEither<void> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTime,
  }) async => const Right(null);

  @override
  FutureEither<void> updateAppointmentStatus({
    required String appointmentId,
    required BookingStatus status,
  }) async => const Right(null);

  void dispose() => controller.close();
}

class _FakeBarberRepo implements BarberRepository {
  BarberProfileEntity profile;

  _FakeBarberRepo(this.profile);

  @override
  FutureEither<BarberProfileEntity?> getMyBarberShop(String ownerId) async =>
      Right(profile);

  @override
  Stream<BarberProfileEntity?> watchMyBarberShop(String ownerId) =>
      const Stream.empty();

  @override
  FutureEither<BarberProfileEntity> saveBarberShop(
    BarberProfileEntity updated,
  ) async {
    profile = updated;
    return Right(updated);
  }

  @override
  FutureEither<BarberProfileEntity> toggleShopOpenStatus({
    required String ownerId,
    required bool isOpen,
  }) async => Right(profile.copyWith(isOpen: isOpen));
}

AppointmentEntity _appt({
  required String id,
  required String clientId,
  required String clientName,
  String phone = '',
  required String service,
  required double price,
  required DateTime date,
  BookingStatus status = BookingStatus.completed,
}) {
  return AppointmentEntity(
    id: id,
    barberShopId: 'shop-1',
    barberShopName: 'Dom Bigode',
    clientId: clientId,
    clientName: clientName,
    clientPhone: phone,
    servicesSummary: service,
    totalPrice: price,
    totalDurationMinutes: 30,
    scheduledDate: date,
    scheduledTime: '10:00',
    status: status,
  );
}

void main() {
  group('BarberClientsCalculator', () {
    final sampleAppointments = [
      _appt(
        id: '1',
        clientId: 'c1',
        clientName: 'Lucas Silva',
        phone: '11999991111',
        service: 'Corte Degradê',
        price: 50,
        date: DateTime(2026, 6, 10),
      ),
      _appt(
        id: '2',
        clientId: 'c1',
        clientName: 'Lucas Silva',
        phone: '11999991111',
        service: 'Corte + Barba',
        price: 80,
        date: DateTime(2026, 6, 18),
      ),
      _appt(
        id: '3',
        clientId: 'c1',
        clientName: 'Lucas Silva',
        phone: '11999991111',
        service: 'Barba',
        price: 35,
        date: DateTime(2026, 6, 25),
      ),
      _appt(
        id: '4',
        clientId: 'c1',
        clientName: 'Lucas Silva',
        phone: '11999991111',
        service: 'Corte',
        price: 45,
        date: DateTime(2026, 6, 26),
        status: BookingStatus.cancelled,
      ),
      _appt(
        id: '5',
        clientId: 'manual_1',
        clientName: 'Rafael Costa',
        phone: '11988882222',
        service: 'Corte Social',
        price: 200,
        date: DateTime(2026, 6, 20),
      ),
    ];

    test('aggregates visits, spend, VIP status, notes, search, and sorting', () {
      final clients = BarberClientsCalculator.buildClients(
        sampleAppointments,
        clientNotes: const {'uid_c1': 'Prefere degradê navalhado'},
        sort: BarberClientsSort.mostVisits,
      );

      expect(clients.length, 2);
      final lucas = clients.first;
      expect(lucas.name, 'Lucas Silva');
      expect(lucas.totalVisits, 3);
      expect(lucas.cancelledVisits, 1);
      expect(lucas.totalSpent, 165.0);
      expect(lucas.isVip, isTrue);
      expect(lucas.note, 'Prefere degradê navalhado');

      final bySpend = BarberClientsCalculator.buildClients(
        sampleAppointments,
        sort: BarberClientsSort.highestSpent,
      );
      expect(bySpend.first.name, 'Rafael Costa');

      final searchedByNote = BarberClientsCalculator.buildClients(
        sampleAppointments,
        clientNotes: const {'uid_c1': 'Prefere degradê navalhado'},
        query: 'navalhado',
      );
      expect(searchedByNote.length, 1);
      expect(searchedByNote.first.name, 'Lucas Silva');
    });
  });

  group('BarberClientsPage', () {
    testWidgets('displays clients, filters search, and saves barber note', (
      tester,
    ) async {
      final apptRepo = _FakeAppointmentRepo();
      final barberRepo = _FakeBarberRepo(
        BarberProfileEntity(
          id: 'shop-1',
          ownerId: 'shop-1',
          name: 'Dom Bigode',
          onboardingCompleted: true,
          workingHours: DayWorkingHours.defaultSchedule(),
        ),
      );

      final agendaBloc = BarberAgendaBloc(
        WatchBarberAppointments(apptRepo),
        UpdateAppointmentStatus(apptRepo),
        CreateAppointment(apptRepo),
        RescheduleAppointment(apptRepo),
      )..add(const WatchBarberAgendaEvent('shop-1'));

      final shopBloc = BarberShopBloc(
        GetMyBarberShop(barberRepo),
        SaveBarberShop(barberRepo),
        ToggleShopOpenStatus(barberRepo),
      )..add(const LoadMyBarberShopEvent('shop-1'));

      addTearDown(() {
        agendaBloc.close();
        shopBloc.close();
        apptRepo.dispose();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: agendaBloc),
              BlocProvider.value(value: shopBloc),
            ],
            child: const BarberClientsPage(),
          ),
        ),
      );

      apptRepo.controller.add([
        _appt(
          id: '1',
          clientId: 'c1',
          clientName: 'Lucas Silva',
          phone: '11999991111',
          service: 'Corte Degradê',
          price: 50,
          date: DateTime(2026, 6, 10),
        ),
        _appt(
          id: '2',
          clientId: 'c2',
          clientName: 'Pedro Souza',
          phone: '11977773333',
          service: 'Barba',
          price: 30,
          date: DateTime(2026, 6, 12),
        ),
      ]);
      await tester.pumpAndSettle();

      expect(find.text('Lucas Silva'), findsOneWidget);
      expect(find.text('Pedro Souza'), findsOneWidget);

      // Search filters the list
      await tester.enterText(find.byType(TextField).first, 'Lucas');
      await tester.pumpAndSettle();
      expect(find.text('Lucas Silva'), findsOneWidget);
      expect(find.text('Pedro Souza'), findsNothing);

      // Open details sheet and save an internal note
      await tester.tap(find.text('Lucas Silva'));
      await tester.pumpAndSettle();

      expect(find.text('Anotações internas do barbeiro'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField).last,
        'Máquina 1 nas laterais',
      );
      await tester.tap(find.text('Salvar anotação'));
      await tester.pumpAndSettle();

      expect(barberRepo.profile.clientNotes['uid_c1'], 'Máquina 1 nas laterais');
      expect(find.text('Máquina 1 nas laterais'), findsOneWidget);
    });
  });
}
