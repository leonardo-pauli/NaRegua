import 'package:barber_flow/features/barber/data/models/appointment_model.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppointmentModel', () {
    test('round-trips through toMap and fromMap preserving fields', () {
      final model = AppointmentModel(
        id: 'appt-1',
        barberShopId: 'shop-1',
        barberShopName: 'Dom Bigode',
        clientId: 'client-1',
        clientName: 'Carlos Silva',
        clientPhone: '+5511999999999',
        servicesSummary: 'Corte + Barba',
        totalPrice: 80.0,
        totalDurationMinutes: 55,
        scheduledDate: DateTime(2026, 12, 7),
        scheduledTime: '14:30',
        professionalName: 'João',
        paymentMethod: 'app',
        notes: 'Degradê baixo',
        status: BookingStatus.confirmed,
      );

      final map = model.toMap();
      expect(map['scheduledDate'], '2026-12-07');
      expect(map['status'], 'confirmed');

      final restored = AppointmentModel.fromMap(map, documentId: 'appt-1');
      expect(restored, equals(model));
    });

    test('computes next status workflow transitions accurately', () {
      final base = AppointmentModel(
        id: 'a1',
        barberShopId: 's1',
        barberShopName: 'Shop',
        clientId: 'c1',
        clientName: 'Ana',
        servicesSummary: 'Corte',
        totalPrice: 40,
        totalDurationMinutes: 30,
        scheduledDate: DateTime(2026, 12, 7),
        scheduledTime: '10:00',
        status: BookingStatus.pending,
      );

      expect(base.nextStatus, BookingStatus.confirmed);
      expect(base.nextActionLabel, 'Confirmar');
      expect(base.canCancel, isTrue);

      final confirmed = base.copyWith(status: BookingStatus.confirmed);
      expect(confirmed.nextStatus, isNull);
      expect(confirmed.nextActionLabel, isNull);

      final inProgress = base.copyWith(status: BookingStatus.inProgress);
      expect(inProgress.nextStatus, BookingStatus.completed);
      expect(inProgress.nextActionLabel, 'Concluir agora');

      final completed = base.copyWith(status: BookingStatus.completed);
      expect(completed.nextStatus, isNull);
      expect(completed.canCancel, isFalse);
    });

    test('resolves automatic time-based status transitions', () {
      final confirmed = AppointmentModel(
        id: 'auto-1',
        barberShopId: 'shop-1',
        barberShopName: 'Dom Bigode',
        clientId: 'c1',
        clientName: 'Ana',
        servicesSummary: 'Corte',
        totalPrice: 40,
        totalDurationMinutes: 30,
        scheduledDate: DateTime(2026, 12, 7),
        scheduledTime: '10:00',
        status: BookingStatus.confirmed,
      );

      expect(
        confirmed.effectiveStatus(DateTime(2026, 12, 7, 9, 59)),
        BookingStatus.confirmed,
      );
      expect(
        confirmed.effectiveStatus(DateTime(2026, 12, 7, 10, 0)),
        BookingStatus.inProgress,
      );
      expect(
        confirmed.effectiveStatus(DateTime(2026, 12, 7, 10, 15)),
        BookingStatus.inProgress,
      );
      expect(
        confirmed.effectiveStatus(DateTime(2026, 12, 7, 10, 30)),
        BookingStatus.completed,
      );

      final pending = confirmed.copyWith(status: BookingStatus.pending);
      expect(
        pending.effectiveStatus(DateTime(2026, 12, 7, 11, 0)),
        BookingStatus.pending,
      );
    });
  });
}
