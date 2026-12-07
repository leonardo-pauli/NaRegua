import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/booking/data/mappers/appointment_to_booking_mapper.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';
import 'package:barber_flow/features/home/domain/entities/mock_barber_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppointmentToBookingMapper maps appointment using known shop and status', () {
    final appt = AppointmentEntity(
      id: 'appt-99',
      barberShopId: mockBarberShop.id,
      barberShopName: mockBarberShop.name,
      clientId: 'client-1',
      clientName: 'Pedro',
      servicesSummary: 'Corte + Barba',
      totalPrice: 80.0,
      totalDurationMinutes: 50,
      scheduledDate: DateTime(2026, 12, 10),
      scheduledTime: '15:00',
      professionalName: 'Primeiro disponível',
      paymentMethod: 'app',
      notes: 'Sem navalha',
      status: BookingStatus.inProgress,
    );

    final booking = AppointmentToBookingMapper.toBooking(
      appt,
      knownShops: [mockBarberShop],
    );

    expect(booking.id, 'appt-99');
    expect(booking.barberShop.id, mockBarberShop.id);
    expect(booking.status, BookingStatus.inProgress);
    expect(booking.totalPrice, 80.0);
    expect(booking.anyBarber, isTrue);
    expect(booking.notes, 'Sem navalha');

    final store = BookingStore();
    store.replaceAll([booking]);
    expect(store.activeBookings.length, 1);
    store.clear();
    expect(store.value, isEmpty);
  });
}
