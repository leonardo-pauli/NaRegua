import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';
import 'package:barber_flow/features/home/domain/entities/mock_barber_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BookingEntity & BookingStore', () {
    test('calculates total price, duration, and summary for multiple services', () {
      final services = mockBarberShop.services.take(2).toList();
      final booking = BookingEntity(
        barberShop: mockBarberShop,
        selectedServices: services,
        anyBarber: true,
      );

      expect(booking.totalPrice, 80.0);
      expect(booking.totalDurationMinutes, 60);
      expect(booking.formattedTotalDuration, '1h');
      expect(
        booking.servicesSummary,
        'Corte Degradê / Na Régua + Barba Completa',
      );
      expect(booking.professionalLabel, 'Primeiro disponível');
    });

    test('supports multiple active bookings, rescheduling, and history on cancel', () {
      final store = BookingStore();
      final first = BookingEntity(
        id: 'b1',
        barberShop: mockBarberShop,
        selectedServices: [mockBarberShop.services.first],
        selectedDate: DateTime(2026, 12, 10),
        selectedTime: '14:30',
      );
      final second = BookingEntity(
        id: 'b2',
        barberShop: mockBarberShop,
        selectedServices: [mockBarberShop.services[1]],
        selectedDate: DateTime(2026, 12, 5),
        selectedTime: '10:00',
      );

      store.addBooking(first);
      store.addBooking(second);

      expect(store.activeBookings.length, 2);
      expect(store.nextActiveBooking?.id, 'b2');

      store.rescheduleBooking(
        bookingId: 'b2',
        newDate: DateTime(2026, 12, 12),
        newTime: '16:30',
      );
      expect(store.nextActiveBooking?.id, 'b1');

      store.cancelBooking('b1');
      expect(store.activeBookings.length, 1);
      expect(store.historyBookings.length, 1);
      expect(store.historyBookings.first.status, BookingStatus.cancelled);
    });

    test('copyForRebooking preserves shop, services, barber, and notes without date/time', () {
      final original = BookingEntity(
        id: 'orig',
        barberShop: mockBarberShop,
        selectedServices: mockBarberShop.services.take(2).toList(),
        selectedBarber: mockBarberShop.team.first,
        selectedDate: DateTime(2026, 12, 10),
        selectedTime: '09:30',
        notes: 'Degradê na zero',
        status: BookingStatus.cancelled,
      );

      final rebooking = original.copyForRebooking();

      expect(rebooking.id, isNot(original.id));
      expect(rebooking.selectedServices.length, 2);
      expect(rebooking.selectedBarber?.id, original.selectedBarber?.id);
      expect(rebooking.notes, 'Degradê na zero');
      expect(rebooking.selectedDate, isNull);
      expect(rebooking.selectedTime, isNull);
      expect(rebooking.isActive, isTrue);
    });
  });
}
