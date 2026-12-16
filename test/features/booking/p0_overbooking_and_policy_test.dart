import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/barber/data/datasources/appointment_remote_datasource.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/presentation/pages/booking_details_page.dart';
import 'package:barber_flow/features/booking/presentation/pages/my_bookings_page.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';
import 'package:barber_flow/features/home/domain/entities/barber_service.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

BarberShop _shopWithPolicy(int policyHours) {
  return BarberShop(
    id: 'shop-p0',
    name: 'Barbearia Na Régua',
    subtitle: 'Corte e barba',
    address: 'Rua Central, 100',
    distance: '1.2 km',
    rating: 4.9,
    reviewsCount: 12,
    imageUrl: '',
    isOpen: true,
    aboutText: 'Barbearia moderna',
    weekdayHours: '09:00 - 19:00',
    weekendHours: '09:00 - 15:00',
    isSoloBarber: true,
    availableTimeSlots: const ['09:00', '10:00', '11:00', '14:00'],
    team: const [],
    reviews: const [],
    cancellationPolicyHours: policyHours,
    services: const [
      BarberService(
        id: 'srv-1',
        name: 'Corte Degradê',
        description: 'Corte com acabamento na navalha',
        imageUrl: '',
        price: 45,
        durationMinutes: 30,
      ),
    ],
  );
}

void main() {
  tearDown(() {
    bookingStore.clear();
  });

  group('P0.1 — Public occupiedSlots mirror & atomic slot lock helpers', () {
    test('buildOccupiedSlotMap contains zero client PII and round-trips', () {
      final map = AppointmentRemoteDataSourceImpl.buildOccupiedSlotMap(
        appointmentId: 'appt-123',
        barberShopId: 'shop-1',
        dateKey: '2026-12-20',
        scheduledTime: ' 14:30 ',
        totalDurationMinutes: 45,
        professionalName: 'Carlos Silva',
        status: BookingStatus.confirmed,
      );

      expect(map.containsKey('clientId'), isFalse);
      expect(map.containsKey('clientName'), isFalse);
      expect(map.containsKey('clientPhone'), isFalse);
      expect(map.containsKey('notes'), isFalse);
      expect(map.containsKey('totalPrice'), isFalse);

      expect(map['appointmentId'], 'appt-123');
      expect(map['barberShopId'], 'shop-1');
      expect(map['scheduledDate'], '2026-12-20');
      expect(map['scheduledTime'], '14:30');
      expect(map['totalDurationMinutes'], 45);
      expect(map['professionalName'], 'Carlos Silva');
      expect(map['status'], 'confirmed');

      final slot = AppointmentRemoteDataSourceImpl.occupiedSlotToAppointment(
        map,
        documentId: 'appt-123',
        barberShopId: 'shop-1',
      );
      expect(slot.id, 'appt-123');
      expect(slot.clientId, isEmpty);
      expect(slot.clientName, isEmpty);
      expect(slot.scheduledDate, DateTime(2026, 12, 20));
      expect(slot.scheduledTime, '14:30');
      expect(slot.totalDurationMinutes, 45);
      expect(slot.professionalName, 'Carlos Silva');
      expect(slot.isActive, isTrue);
    });

    test('buildSlotLockId generates deterministic solo vs team lock IDs', () {
      final soloId = AppointmentRemoteDataSourceImpl.buildSlotLockId(
        dateKey: '2026-12-20',
        scheduledTime: '09:30',
        professionalName: 'João Barbeiro',
        isSoloBarber: true,
      );
      expect(soloId, '2026-12-20_0930_solo');

      final teamId = AppointmentRemoteDataSourceImpl.buildSlotLockId(
        dateKey: '2026-12-20',
        scheduledTime: '09:30',
        professionalName: 'Carlos Silva',
        isSoloBarber: false,
      );
      expect(teamId, '2026-12-20_0930_carlos_silva');
    });
  });

  group('P0.4 — Rescheduling enforces cancellationPolicyHours notice window', () {
    test('canRescheduleWithPolicy blocks within cutoff and allows outside', () {
      final now = DateTime(2026, 12, 20, 10, 0);
      final shop = _shopWithPolicy(2);

      final insideCutoff = BookingEntity(
        id: 'b-soon',
        barberShop: shop,
        selectedServices: shop.services,
        selectedDate: DateTime(2026, 12, 20),
        selectedTime: '11:00',
      );
      expect(insideCutoff.canRescheduleWithPolicy(now), isFalse);

      final outsideCutoff = BookingEntity(
        id: 'b-later',
        barberShop: shop,
        selectedServices: shop.services,
        selectedDate: DateTime(2026, 12, 20),
        selectedTime: '14:00',
      );
      expect(outsideCutoff.canRescheduleWithPolicy(now), isTrue);
    });

    testWidgets(
      'BookingDetailsPage disables Remarcar Horário when inside policy cutoff',
      (tester) async {
        final soon = DateTime.now().add(const Duration(minutes: 30));
        final timeStr =
            '${soon.hour.toString().padLeft(2, '0')}:${soon.minute.toString().padLeft(2, '0')}';
        final shop = _shopWithPolicy(3);
        final booking = BookingEntity(
          id: 'b-details-locked',
          barberShop: shop,
          selectedServices: shop.services,
          selectedDate: DateTime(soon.year, soon.month, soon.day),
          selectedTime: timeStr,
          status: BookingStatus.confirmed,
        );
        bookingStore.addBooking(booking);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: BookingDetailsPage(booking: booking),
          ),
        );
        await tester.pumpAndSettle();

        final rescheduleBtn = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Remarcar Horário'),
        );
        final cancelBtn = tester.widget<OutlinedButton>(
          find.widgetWithText(OutlinedButton, 'Cancelar Agendamento'),
        );
        expect(rescheduleBtn.onPressed, isNull);
        expect(cancelBtn.onPressed, isNull);
        expect(
          find.textContaining('Prazo para cancelar ou remarcar pelo app encerrado'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'MyBookingsPage shows policy dialog when trying to reschedule inside cutoff',
      (tester) async {
        final soon = DateTime.now().add(const Duration(minutes: 30));
        final timeStr =
            '${soon.hour.toString().padLeft(2, '0')}:${soon.minute.toString().padLeft(2, '0')}';
        final shop = _shopWithPolicy(3);
        final booking = BookingEntity(
          id: 'b-my-locked',
          barberShop: shop,
          selectedServices: shop.services,
          selectedDate: DateTime(soon.year, soon.month, soon.day),
          selectedTime: timeStr,
          status: BookingStatus.confirmed,
        );
        bookingStore.addBooking(booking);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MyBookingsPage(showBackButton: false),
          ),
        );
        await tester.pumpAndSettle();

        final remarcarFinder = find.text('Remarcar');
        await tester.ensureVisible(remarcarFinder);
        await tester.tap(remarcarFinder);
        await tester.pumpAndSettle();

        expect(find.text('Prazo para remarcar encerrado'), findsOneWidget);
      },
    );
  });
}
