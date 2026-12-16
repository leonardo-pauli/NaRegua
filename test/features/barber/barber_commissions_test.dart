import 'dart:async';

import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/data/models/shop_team_member_model.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/financial_summary_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_team_member_entity.dart';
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
import 'package:barber_flow/features/barber/presentation/pages/barber_financial_page.dart';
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

void main() {
  group('Team commission model and calculator', () {
    test('ShopTeamMemberModel serializes commissionPercent and defaults to 50%', () {
      final member = const ShopTeamMemberEntity(
        id: 't1',
        name: 'Carlos',
        role: 'Barbeiro Sênior',
        commissionPercent: 60,
      );
      final map = ShopTeamMemberModel.fromEntity(member).toMap();
      expect(map['commissionPercent'], 60.0);

      final parsed = ShopTeamMemberModel.entityFromMap(map);
      expect(parsed.commissionPercent, 60.0);

      final fallback = ShopTeamMemberModel.entityFromMap({
        'id': 't2',
        'name': 'Marcos',
      });
      expect(fallback.commissionPercent, 50.0);
    });

    test('FinancialSummaryCalculator computes per-professional commissions and filters by barber', () {
      final today = DateTime(2026, 6, 15);
      final team = const [
        ShopTeamMemberEntity(
          id: 't1',
          name: 'Carlos',
          role: 'Barbeiro',
          commissionPercent: 60,
        ),
        ShopTeamMemberEntity(
          id: 't2',
          name: 'Marcos',
          role: 'Barbeiro',
          commissionPercent: 40,
        ),
      ];

      final appointments = [
        AppointmentEntity(
          id: 'a1',
          barberShopId: 'shop-1',
          barberShopName: 'Dom Bigode',
          clientId: 'c1',
          clientName: 'João',
          servicesSummary: 'Corte + Barba',
          totalPrice: 100,
          totalDurationMinutes: 60,
          scheduledDate: today,
          scheduledTime: '10:00',
          professionalName: 'Carlos',
          status: BookingStatus.completed,
        ),
        AppointmentEntity(
          id: 'a2',
          barberShopId: 'shop-1',
          barberShopName: 'Dom Bigode',
          clientId: 'c2',
          clientName: 'Pedro',
          servicesSummary: 'Corte',
          totalPrice: 50,
          totalDurationMinutes: 30,
          scheduledDate: today,
          scheduledTime: '11:00',
          professionalName: 'Marcos',
          status: BookingStatus.completed,
        ),
      ];

      final summary = FinancialSummaryCalculator.calculate(
        appointments,
        period: FinancialPeriod.today,
        team: team,
        now: today,
      );

      expect(summary.completedRevenue, 150.0);
      expect(summary.totalCommissionPayout, 80.0); // 60 + 20
      expect(summary.shopNetRevenue, 70.0); // 40 + 30
      expect(summary.professionalCommissions.length, 2);
      expect(summary.professionalCommissions.first.professionalName, 'Carlos');
      expect(summary.professionalCommissions.first.commissionAmount, 60.0);

      final filtered = FinancialSummaryCalculator.calculate(
        appointments,
        period: FinancialPeriod.today,
        team: team,
        professionalFilter: 'Marcos',
        now: today,
      );
      expect(filtered.completedRevenue, 50.0);
      expect(filtered.completedCount, 1);
    });
  });

  group('BarberFinancialPage commissions UI', () {
    testWidgets('shows team commissions breakdown and filters by professional', (
      tester,
    ) async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final apptRepo = _FakeAppointmentRepo();
      final barberRepo = _FakeBarberRepo(
        BarberProfileEntity(
          id: 'shop-1',
          ownerId: 'shop-1',
          name: 'Dom Bigode',
          isSoloBarber: false,
          onboardingCompleted: true,
          workingHours: DayWorkingHours.defaultSchedule(),
          team: const [
            ShopTeamMemberEntity(
              id: 't1',
              name: 'Carlos',
              role: 'Barbeiro',
              commissionPercent: 60,
            ),
            ShopTeamMemberEntity(
              id: 't2',
              name: 'Marcos',
              role: 'Barbeiro',
              commissionPercent: 40,
            ),
          ],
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
            child: const BarberFinancialPage(),
          ),
        ),
      );

      apptRepo.controller.add([
        AppointmentEntity(
          id: 'a1',
          barberShopId: 'shop-1',
          barberShopName: 'Dom Bigode',
          clientId: 'c1',
          clientName: 'João',
          servicesSummary: 'Corte + Barba',
          totalPrice: 100,
          totalDurationMinutes: 60,
          scheduledDate: today,
          scheduledTime: '10:00',
          professionalName: 'Carlos',
          status: BookingStatus.completed,
        ),
        AppointmentEntity(
          id: 'a2',
          barberShopId: 'shop-1',
          barberShopName: 'Dom Bigode',
          clientId: 'c2',
          clientName: 'Pedro',
          servicesSummary: 'Corte',
          totalPrice: 50,
          totalDurationMinutes: 30,
          scheduledDate: today,
          scheduledTime: '11:00',
          professionalName: 'Marcos',
          status: BookingStatus.completed,
        ),
      ]);
      await tester.pumpAndSettle();

      // Scroll to Commissions section
      await tester.scrollUntilVisible(
        find.text('Comissões por Profissional'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Comissões por Profissional'), findsOneWidget);
      expect(find.text('R\$ 80,00'), findsWidgets); // total repasses
      expect(find.text('R\$ 70,00'), findsWidgets); // líquido da casa

      // Scroll back to top and filter by Marcos
      await tester.scrollUntilVisible(
        find.text('Todos'),
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.widgetWithText(ChoiceChip, 'Marcos'));
      await tester.pumpAndSettle();
      expect(find.text('R\$ 50,00'), findsWidgets);
    });
  });
}
