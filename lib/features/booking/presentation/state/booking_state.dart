import 'package:flutter/foundation.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';

class BookingStore extends ValueNotifier<List<BookingEntity>> {
  BookingStore() : super(const []);

  Future<void> Function()? _onRefresh;

  void attachRefreshHandler(Future<void> Function()? handler) {
    _onRefresh = handler;
  }

  Future<void> refresh() async {
    final handler = _onRefresh;
    if (handler != null) {
      await handler();
    }
  }

  List<BookingEntity> get activeBookings =>
      value.where((booking) => booking.isActive).toList();

  List<BookingEntity> get historyBookings =>
      value.where((booking) => !booking.isActive).toList();

  BookingEntity? get nextActiveBooking {
    final active = activeBookings;
    if (active.isEmpty) return null;
    active.sort((a, b) {
      final dateA = a.selectedDate ?? DateTime.now();
      final dateB = b.selectedDate ?? DateTime.now();
      final cmp = dateA.compareTo(dateB);
      if (cmp != 0) return cmp;
      return (a.selectedTime ?? '').compareTo(b.selectedTime ?? '');
    });
    return active.first;
  }

  void replaceAll(List<BookingEntity> bookings) {
    value = List<BookingEntity>.from(bookings);
  }

  void clear() {
    value = const [];
  }

  void addBooking(BookingEntity booking) {
    booking.status = BookingStatus.confirmed;
    value = [booking, ...value.where((b) => b.id != booking.id)];
  }

  void rescheduleBooking({
    required String bookingId,
    required DateTime newDate,
    required String newTime,
  }) {
    final updated = value.map((booking) {
      if (booking.id == bookingId) {
        booking.selectedDate = newDate;
        booking.selectedTime = newTime;
      }
      return booking;
    }).toList();
    value = updated;
  }

  void cancelBooking(String bookingId) {
    final updated = value.map((booking) {
      if (booking.id == bookingId) {
        booking.status = BookingStatus.cancelled;
      }
      return booking;
    }).toList();
    value = updated;
  }
}

final BookingStore bookingStore = BookingStore();
