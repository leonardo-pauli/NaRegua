import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/presentation/widgets/appointment_card.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/presentation/pages/booking_details_page.dart';
import 'package:barber_flow/features/home/domain/entities/barber_service.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

BarberShop _shop({int policyHours = 2}) {
  return BarberShop(
    id: 'shop-1',
    name: 'Dom Bigode',
    subtitle: 'Corte & Barba',
    imageUrl: '',
    address: 'Av. Paulista, 1000',
    distance: '1 km',
    rating: 4.9,
    reviewsCount: 10,
    isOpen: true,
    aboutText: 'Barbearia',
    weekdayHours: '09:00 - 19:00',
    weekendHours: '09:00 - 17:00',
    isSoloBarber: true,
    team: const [],
    services: const [
      BarberService(
        id: 's1',
        name: 'Corte',
        description: '',
        price: 40,
        durationMinutes: 30,
        imageUrl: '',
      ),
    ],
    reviews: const [],
    availableTimeSlots: const ['09:00', '10:00', '14:00'],
    cancellationPolicyHours: policyHours,
  );
}

void main() {
  group('Cancellation policy & No-show rules', () {
    test('BookingEntity.canCancelWithPolicy enforces minimum hours window', () {
      final booking2h = BookingEntity(
        id: 'b1',
        barberShop: _shop(policyHours: 2),
        selectedDate: DateTime(2026, 6, 15),
        selectedTime: '14:00',
      );

      // 3 hours before -> allowed
      expect(
        booking2h.canCancelWithPolicy(DateTime(2026, 6, 15, 11, 0)),
        isTrue,
      );
      // Exactly 2 hours before -> allowed
      expect(
        booking2h.canCancelWithPolicy(DateTime(2026, 6, 15, 12, 0)),
        isTrue,
      );
      // 1h30 before -> blocked
      expect(
        booking2h.canCancelWithPolicy(DateTime(2026, 6, 15, 12, 30)),
        isFalse,
      );

      // Policy 0 -> always allowed
      final freeBooking = BookingEntity(
        id: 'b2',
        barberShop: _shop(policyHours: 0),
        selectedDate: DateTime(2026, 6, 15),
        selectedTime: '14:00',
      );
      expect(
        freeBooking.canCancelWithPolicy(DateTime(2026, 6, 15, 13, 55)),
        isTrue,
      );
    });

    test('BookingStatus.noShow is inactive and excluded from post-service reviews', () {
      final appt = AppointmentEntity(
        id: 'a1',
        barberShopId: 'shop-1',
        barberShopName: 'Dom Bigode',
        clientId: 'c1',
        clientName: 'João',
        servicesSummary: 'Corte',
        totalPrice: 40,
        totalDurationMinutes: 30,
        scheduledDate: DateTime(2026, 6, 10),
        scheduledTime: '10:00',
        status: BookingStatus.noShow,
      );

      expect(appt.isActive, isFalse);
      expect(appt.nextStatus, isNull);
      expect(appt.isEligibleForReview(DateTime(2026, 6, 20)), isFalse);
    });
  });

  group('AppointmentCard No-show action', () {
    testWidgets('marks confirmed appointment as noShow after confirmation', (
      tester,
    ) async {
      BookingStatus? emittedStatus;
      final appt = AppointmentEntity(
        id: 'a1',
        barberShopId: 'shop-1',
        barberShopName: 'Dom Bigode',
        clientId: 'c1',
        clientName: 'João Silva',
        servicesSummary: 'Corte',
        totalPrice: 40,
        totalDurationMinutes: 30,
        scheduledDate: DateTime(2026, 6, 15),
        scheduledTime: '14:00',
        status: BookingStatus.confirmed,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AppointmentCard(
                appointment: appt,
                isUpdating: false,
                onStatusChange: (status) => emittedStatus = status,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Não compareceu (No-show)'), findsOneWidget);
      await tester.tap(find.text('Não compareceu (No-show)'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Marcar No-show'));
      await tester.pumpAndSettle();

      expect(emittedStatus, BookingStatus.noShow);
    });
  });

  group('BookingDetailsPage cancellation policy UI', () {
    testWidgets('disables cancel button when inside cancellation policy window', (
      tester,
    ) async {
      final soon = DateTime.now().add(const Duration(minutes: 30));
      final hh = soon.hour.toString().padLeft(2, '0');
      final mm = soon.minute.toString().padLeft(2, '0');

      final booking = BookingEntity(
        id: 'b1',
        barberShop: _shop(policyHours: 4),
        selectedServices: const [
          BarberService(
            id: 's1',
            name: 'Corte',
            description: '',
            price: 40,
            durationMinutes: 30,
            imageUrl: '',
          ),
        ],
        selectedDate: DateTime(soon.year, soon.month, soon.day),
        selectedTime: '$hh:$mm',
        status: BookingStatus.confirmed,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BookingDetailsPage(booking: booking),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Prazo para cancelar ou remarcar pelo app encerrado'),
        findsOneWidget,
      );

      final cancelButton = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, 'Cancelar Agendamento'),
      );
      expect(cancelButton.onPressed, isNull);

      final rescheduleButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Remarcar Horário'),
      );
      expect(rescheduleButton.onPressed, isNull);
    });
  });
}
