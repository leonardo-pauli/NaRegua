import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/domain/utils/slot_availability.dart';
import 'package:barber_flow/features/booking/presentation/pages/date_time_selection_page.dart';
import 'package:barber_flow/features/home/domain/entities/mock_barber_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AppointmentEntity _appt({
  required String id,
  required DateTime date,
  required String time,
  int duration = 30,
  String professionalName = '',
  BookingStatus status = BookingStatus.confirmed,
}) {
  return AppointmentEntity(
    id: id,
    barberShopId: '1',
    barberShopName: 'Barbearia Na Régua Prime',
    clientId: 'c1',
    clientName: 'Cliente $id',
    servicesSummary: 'Corte',
    totalPrice: 45,
    totalDurationMinutes: duration,
    scheduledDate: date,
    scheduledTime: time,
    professionalName: professionalName,
    status: status,
  );
}

void main() {
  final futureDate = DateTime(2027, 1, 15);
  const slots = ['09:00', '09:30', '10:00', '10:30', '11:00', '11:30'];

  group('SlotAvailability', () {
    test('blocks overlapping slots considering both existing and requested durations', () {
      final existing = [
        _appt(id: 'a1', date: futureDate, time: '10:00', duration: 55),
      ];

      final unavailableFor30 = SlotAvailability.getUnavailableSlots(
        allSlots: slots,
        selectedDate: futureDate,
        requestedDurationMinutes: 30,
        appointments: existing,
        isSoloBarber: true,
      );
      expect(unavailableFor30, equals({'10:00', '10:30'}));

      final unavailableFor45 = SlotAvailability.getUnavailableSlots(
        allSlots: slots,
        selectedDate: futureDate,
        requestedDurationMinutes: 45,
        appointments: existing,
        isSoloBarber: true,
      );
      expect(unavailableFor45, equals({'09:30', '10:00', '10:30'}));
    });

    test('ignores cancelled appointments and self appointment during reschedule', () {
      final existing = [
        _appt(
          id: 'cancelled',
          date: futureDate,
          time: '09:30',
          status: BookingStatus.cancelled,
        ),
        _appt(id: 'self', date: futureDate, time: '10:00', duration: 30),
      ];

      final unavailable = SlotAvailability.getUnavailableSlots(
        allSlots: slots,
        selectedDate: futureDate,
        requestedDurationMinutes: 30,
        appointments: existing,
        isSoloBarber: true,
        ignoreAppointmentId: 'self',
      );
      expect(unavailable, isEmpty);
    });

    test('handles team barbershops per professional and any-barber mode', () {
      final existing = [
        _appt(
          id: 'a1',
          date: futureDate,
          time: '10:00',
          professionalName: 'Lucas Silva',
        ),
      ];

      final forLucas = SlotAvailability.getUnavailableSlots(
        allSlots: slots,
        selectedDate: futureDate,
        requestedDurationMinutes: 30,
        appointments: existing,
        isSoloBarber: false,
        selectedProfessionalName: 'Lucas Silva',
        teamMemberNames: const ['Lucas Silva', 'Gabriel Oliveira'],
      );
      expect(forLucas, equals({'10:00'}));

      final forGabriel = SlotAvailability.getUnavailableSlots(
        allSlots: slots,
        selectedDate: futureDate,
        requestedDurationMinutes: 30,
        appointments: existing,
        isSoloBarber: false,
        selectedProfessionalName: 'Gabriel Oliveira',
        teamMemberNames: const ['Lucas Silva', 'Gabriel Oliveira'],
      );
      expect(forGabriel, isEmpty);

      final anyWithOneBusy = SlotAvailability.getUnavailableSlots(
        allSlots: slots,
        selectedDate: futureDate,
        requestedDurationMinutes: 30,
        appointments: existing,
        isSoloBarber: false,
        selectedProfessionalName: null,
        teamMemberNames: const ['Lucas Silva', 'Gabriel Oliveira'],
      );
      expect(anyWithOneBusy, isEmpty);

      final anyWithAllBusy = SlotAvailability.getUnavailableSlots(
        allSlots: slots,
        selectedDate: futureDate,
        requestedDurationMinutes: 30,
        appointments: [
          ...existing,
          _appt(
            id: 'a2',
            date: futureDate,
            time: '10:00',
            professionalName: 'Gabriel Oliveira',
          ),
        ],
        isSoloBarber: false,
        selectedProfessionalName: null,
        teamMemberNames: const ['Lucas Silva', 'Gabriel Oliveira'],
      );
      expect(anyWithAllBusy, equals({'10:00'}));
    });

    test('marks past slots on today as unavailable', () {
      final today = DateTime(2026, 12, 8, 10, 15);
      final unavailable = SlotAvailability.getUnavailableSlots(
        allSlots: slots,
        selectedDate: DateTime(2026, 12, 8),
        requestedDurationMinutes: 30,
        appointments: const [],
        isSoloBarber: true,
        now: today,
      );
      expect(unavailable, equals({'09:00', '09:30', '10:00'}));
    });
  });

  testWidgets('DateTimeSelectionPage disables occupied slots streamed in real time', (
    tester,
  ) async {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final targetDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);

    final booking = BookingEntity(
      barberShop: mockBarberShop,
      selectedServices: [mockBarberShop.services.first],
      selectedBarber: mockBarberShop.team.first,
      selectedDate: targetDate,
    );

    final stream = Stream.value([
      _appt(
        id: 'occ-1',
        date: targetDate,
        time: '10:00',
        duration: 35,
        professionalName: mockBarberShop.team.first.name,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: DateTimeSelectionPage(
          booking: booking,
          appointmentsStream: stream,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Trying to tap occupied slot 10:00 must keep Continue button disabled
    await tester.ensureVisible(find.text('10:00'));
    await tester.tap(find.text('10:00'));
    await tester.pumpAndSettle();

    final buttonAfterOccupied = tester.widget<ElevatedButton>(
      find.byType(ElevatedButton),
    );
    expect(buttonAfterOccupied.onPressed, isNull);

    // Tapping a free slot (13:00) enables Continue button
    await tester.ensureVisible(find.text('13:00'));
    await tester.tap(find.text('13:00'));
    await tester.pumpAndSettle();

    final buttonAfterFree = tester.widget<ElevatedButton>(
      find.byType(ElevatedButton),
    );
    expect(buttonAfterFree.onPressed, isNotNull);
  });
}
