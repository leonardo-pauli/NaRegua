import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/barber/data/models/barber_profile_model.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_state.dart';
import 'package:barber_flow/features/barber/presentation/widgets/appointment_card.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/home/data/models/barber_shop_model.dart';
import 'package:barber_flow/features/home/domain/entities/barber_service.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/widgets/active_booking_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sampleShop = BarberShop(
    id: 'shop-1',
    name: 'Barbearia Central',
    subtitle: 'Cortes clássicos',
    address: 'Rua A, 123',
    rating: 4.9,
    reviewsCount: 12,
    distance: '1 km',
    imageUrl: '',
    isOpen: true,
    aboutText: 'Barbearia tradicional',
    weekdayHours: '09:00 - 19:00',
    weekendHours: '09:00 - 14:00',
    isSoloBarber: true,
    team: const [],
    reviews: const [],
    availableTimeSlots: const ['09:00', '10:00', '14:00'],
    services: const [
      BarberService(
        id: 'svc-1',
        name: 'Corte',
        description: 'Corte social',
        price: 50,
        durationMinutes: 30,
        imageUrl: '',
      ),
    ],
  );

  group('Overdue pending appointment domain rules', () {
    test('AppointmentEntity detects overdue pending and formats label', () {
      final now = DateTime(2026, 12, 15, 11, 30);
      final overduePending = AppointmentEntity(
        id: 'apt-1',
        barberShopId: 'shop-1',
        barberShopName: 'Barbearia Central',
        clientId: 'cli-1',
        clientName: 'João',
        servicesSummary: 'Corte',
        totalPrice: 50,
        totalDurationMinutes: 30,
        scheduledDate: DateTime(2026, 12, 15),
        scheduledTime: '10:00',
        status: BookingStatus.pending,
      );
      final futurePending = overduePending.copyWith(
        id: 'apt-2',
        scheduledTime: '14:00',
      );
      final pastConfirmed = overduePending.copyWith(
        id: 'apt-3',
        status: BookingStatus.confirmed,
      );

      expect(overduePending.isOverduePending(now), isTrue);
      expect(overduePending.statusLabel(now), 'Sem confirmação • Expirado');
      expect(futurePending.isOverduePending(now), isFalse);
      expect(pastConfirmed.isOverduePending(now), isFalse);
    });

    test('BookingEntity detects overdue pending on client side', () {
      final now = DateTime(2026, 12, 15, 11, 30);
      final overdueBooking = BookingEntity(
        id: 'b-1',
        barberShop: sampleShop,
        selectedServices: sampleShop.services,
        selectedDate: DateTime(2026, 12, 15),
        selectedTime: '10:00',
        status: BookingStatus.pending,
      );

      expect(overdueBooking.isOverduePending(now), isTrue);
      expect(
        overdueBooking.statusLabel(now),
        'Sem confirmação • Horário passou',
      );
    });

    test(
      'BarberAgendaLoaded excludes overdue pending from nextInChairAppointment',
      () {
        final now = DateTime(2026, 12, 15, 11, 30);
        final overdue = AppointmentEntity(
          id: 'apt-1',
          barberShopId: 'shop-1',
          barberShopName: 'Barbearia Central',
          clientId: 'cli-1',
          clientName: 'Atrasado',
          servicesSummary: 'Corte',
          totalPrice: 50,
          totalDurationMinutes: 30,
          scheduledDate: DateTime(2026, 12, 15),
          scheduledTime: '10:00',
          status: BookingStatus.pending,
        );
        final upcoming = overdue.copyWith(
          id: 'apt-2',
          clientName: 'Próximo',
          scheduledTime: '14:00',
          status: BookingStatus.confirmed,
        );

        final state = BarberAgendaLoaded(
          allAppointments: [overdue, upcoming],
          referenceDate: now,
        );

        expect(state.overduePendingAppointments.map((a) => a.id), ['apt-1']);
        expect(state.nextInChairAppointment?.id, 'apt-2');
      },
    );
  });

  group('Overdue UI signals', () {
    testWidgets('AppointmentCard renders overdue warning banner for barber', (
      tester,
    ) async {
      final pastDate = DateTime.now().subtract(const Duration(days: 1));
      final overdue = AppointmentEntity(
        id: 'apt-past',
        barberShopId: 'shop-1',
        barberShopName: 'Barbearia Central',
        clientId: 'cli-1',
        clientName: 'Leonardo',
        servicesSummary: 'Corte chave',
        totalPrice: 67,
        totalDurationMinutes: 30,
        scheduledDate: pastDate,
        scheduledTime: '10:00',
        status: BookingStatus.pending,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: AppointmentCard(
              appointment: overdue,
              isUpdating: false,
              onStatusChange: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Sem confirmação • Expirado'), findsOneWidget);
      expect(
        find.textContaining('O horário passou sem confirmação'),
        findsOneWidget,
      );
    });

    testWidgets('ActiveBookingCard renders overdue warning banner for client', (
      tester,
    ) async {
      final pastDate = DateTime.now().subtract(const Duration(days: 1));
      final booking = BookingEntity(
        id: 'b-past',
        barberShop: sampleShop,
        selectedServices: sampleShop.services,
        selectedDate: pastDate,
        selectedTime: '10:00',
        status: BookingStatus.pending,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: ActiveBookingCard(activeBooking: booking)),
        ),
      );

      expect(
        find.textContaining('Sem confirmação • O horário passou'),
        findsOneWidget,
      );
    });
  });

  group('Direct vs manual booking confirmation setting', () {
    test('defaults requireConfirmation to false in models and persists true', () {
      final defaultProfile = BarberProfileModel(
        id: 'shop-1',
        ownerId: 'owner-1',
        name: 'Barbearia Direta',
        workingHours: DayWorkingHours.defaultSchedule(),
      );
      expect(defaultProfile.requireConfirmation, isFalse);
      expect(defaultProfile.toMap()['requireConfirmation'], isFalse);

      final parsedDefaultShop = BarberShopModel.fromFirestoreMap(
        const {'name': 'Barbearia Direta'},
        documentId: 'shop-1',
      );
      expect(parsedDefaultShop.requireConfirmation, isFalse);

      final manualProfile = BarberProfileModel.fromEntity(
        defaultProfile.copyWith(requireConfirmation: true),
      );
      expect(manualProfile.toMap()['requireConfirmation'], isTrue);

      final parsedManualShop = BarberShopModel.fromFirestoreMap(
        manualProfile.toMap(),
        documentId: 'shop-1',
      );
      expect(parsedManualShop.requireConfirmation, isTrue);
    });
  });
}
