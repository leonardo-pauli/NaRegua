import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/financial_summary_entity.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:flutter_test/flutter_test.dart';

AppointmentEntity _buildAppt({
  required String id,
  required DateTime date,
  required double price,
  required BookingStatus status,
  String paymentMethod = 'app',
}) {
  return AppointmentEntity(
    id: id,
    barberShopId: 'shop-1',
    barberShopName: 'Dom Bigode',
    clientId: 'c1',
    clientName: 'Cliente $id',
    servicesSummary: 'Corte',
    totalPrice: price,
    totalDurationMinutes: 30,
    scheduledDate: date,
    scheduledTime: '10:00',
    paymentMethod: paymentMethod,
    status: status,
  );
}

void main() {
  group('FinancialSummaryCalculator', () {
    final now = DateTime(2026, 12, 7, 14, 0);
    final today = DateTime(2026, 12, 7);
    final twoDaysAgo = DateTime(2026, 12, 5);
    final lastMonth = DateTime(2026, 11, 20);

    final appointments = [
      _buildAppt(
        id: '1',
        date: today,
        price: 50,
        status: BookingStatus.completed,
        paymentMethod: 'app',
      ),
      _buildAppt(
        id: '2',
        date: today,
        price: 70,
        status: BookingStatus.completed,
        paymentMethod: 'store',
      ),
      _buildAppt(
        id: '3',
        date: today,
        price: 40,
        status: BookingStatus.confirmed,
      ),
      _buildAppt(
        id: '4',
        date: today,
        price: 30,
        status: BookingStatus.cancelled,
      ),
      _buildAppt(
        id: '5',
        date: twoDaysAgo,
        price: 80,
        status: BookingStatus.completed,
        paymentMethod: 'app',
      ),
      _buildAppt(
        id: '6',
        date: lastMonth,
        price: 100,
        status: BookingStatus.completed,
        paymentMethod: 'app',
      ),
    ];

    test('computes today revenue, projected, ticket, and payment breakdown', () {
      final summary = FinancialSummaryCalculator.calculate(
        appointments,
        period: FinancialPeriod.today,
        now: now,
      );

      expect(summary.completedRevenue, 120.0);
      expect(summary.projectedRevenue, 40.0);
      expect(summary.completedCount, 2);
      expect(summary.activeCount, 1);
      expect(summary.cancelledCount, 1);
      expect(summary.averageTicket, 60.0);
      expect(summary.appPaymentRevenue, 50.0);
      expect(summary.inPersonPaymentRevenue, 70.0);
      expect(summary.lastSevenDays.length, 7);
    });

    test('filters week, month, and all periods accurately', () {
      final week = FinancialSummaryCalculator.calculate(
        appointments,
        period: FinancialPeriod.week,
        now: now,
      );
      expect(week.completedRevenue, 200.0);
      expect(week.completedCount, 3);

      final all = FinancialSummaryCalculator.calculate(
        appointments,
        period: FinancialPeriod.all,
        now: now,
      );
      expect(all.completedRevenue, 300.0);
      expect(all.completedCount, 4);
    });
  });
}
