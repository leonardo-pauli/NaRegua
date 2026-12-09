import 'package:barber_flow/core/services/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationService helpers', () {
    test('computeReminderTime schedules 1 hour before future appointment', () {
      final now = DateTime(2027, 1, 15, 10, 0);
      final reminder = NotificationService.computeReminderTime(
        scheduledDate: DateTime(2027, 1, 15),
        scheduledTime: '14:30',
        now: now,
      );

      expect(reminder, DateTime(2027, 1, 15, 13, 30));
    });

    test('computeReminderTime returns null when reminder time is already in the past', () {
      final now = DateTime(2027, 1, 15, 14, 0);
      final reminder = NotificationService.computeReminderTime(
        scheduledDate: DateTime(2027, 1, 15),
        scheduledTime: '14:30',
        now: now,
      );

      expect(reminder, isNull);
    });

    test('notificationIdForAppointment returns deterministic non-negative int', () {
      final id1 = NotificationService.notificationIdForAppointment('appt-123');
      final id2 = NotificationService.notificationIdForAppointment('appt-123');
      final id3 = NotificationService.notificationIdForAppointment('appt-456');

      expect(id1, greaterThanOrEqualTo(0));
      expect(id1, equals(id2));
      expect(id1, isNot(equals(id3)));
    });
  });
}
