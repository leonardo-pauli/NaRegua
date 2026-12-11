import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';

class PostServiceReviewChecker {
  /// Returns the most recent appointment whose service duration has ended (or
  /// that was completed) and has not yet been reviewed or dismissed.
  static AppointmentEntity? findLatestPendingReview(
    List<AppointmentEntity> appointments, {
    required DateTime now,
  }) {
    final eligible = appointments
        .where((a) => a.isEligibleForReview(now))
        .toList();
    if (eligible.isEmpty) return null;

    eligible.sort(
      (a, b) => b.scheduledEndDateTime.compareTo(a.scheduledEndDateTime),
    );
    return eligible.first;
  }

  /// Returns how long until the earliest upcoming appointment finishes so the
  /// app can schedule a timer while open. Returns null when there are no future
  /// unreviewed appointments.
  static Duration? timeUntilNextReview(
    List<AppointmentEntity> appointments, {
    required DateTime now,
  }) {
    DateTime? soonestEnd;
    for (final appointment in appointments) {
      if (appointment.status == BookingStatus.cancelled ||
          appointment.status == BookingStatus.noShow) {
        continue;
      }
      if (appointment.reviewed || appointment.reviewDismissed) continue;
      if (appointment.status == BookingStatus.completed) continue;

      final end = appointment.scheduledEndDateTime;
      if (end.isAfter(now)) {
        if (soonestEnd == null || end.isBefore(soonestEnd)) {
          soonestEnd = end;
        }
      }
    }

    if (soonestEnd == null) return null;
    // Add 1 second so DateTime.now() is guaranteed >= scheduledEndDateTime.
    return soonestEnd.difference(now) + const Duration(seconds: 1);
  }

  /// Computes the updated average rating (rounded to 1 decimal) and review count.
  static ({double rating, int reviewsCount}) calculateUpdatedRating({
    required double currentRating,
    required int currentCount,
    required double newRating,
  }) {
    final safeCount = currentCount < 0 ? 0 : currentCount;
    final nextCount = safeCount + 1;
    final rawAverage = ((currentRating * safeCount) + newRating) / nextCount;
    final rounded = double.parse(rawAverage.toStringAsFixed(1));
    return (rating: rounded, reviewsCount: nextCount);
  }
}
