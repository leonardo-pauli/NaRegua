import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:equatable/equatable.dart';

enum FinancialPeriod {
  today,
  week,
  month,
  all;

  String get label {
    return switch (this) {
      FinancialPeriod.today => 'Hoje',
      FinancialPeriod.week => '7 dias',
      FinancialPeriod.month => 'Mês',
      FinancialPeriod.all => 'Tudo',
    };
  }
}

class DailyRevenuePoint extends Equatable {
  final DateTime date;
  final String label;
  final double amount;

  const DailyRevenuePoint({
    required this.date,
    required this.label,
    required this.amount,
  });

  @override
  List<Object?> get props => [date, label, amount];
}

class FinancialSummaryEntity extends Equatable {
  final FinancialPeriod period;
  final double completedRevenue;
  final double projectedRevenue;
  final int completedCount;
  final int activeCount;
  final int cancelledCount;
  final double appPaymentRevenue;
  final double inPersonPaymentRevenue;
  final List<DailyRevenuePoint> lastSevenDays;
  final List<AppointmentEntity> completedAppointments;

  const FinancialSummaryEntity({
    required this.period,
    required this.completedRevenue,
    required this.projectedRevenue,
    required this.completedCount,
    required this.activeCount,
    required this.cancelledCount,
    required this.appPaymentRevenue,
    required this.inPersonPaymentRevenue,
    required this.lastSevenDays,
    required this.completedAppointments,
  });

  double get averageTicket =>
      completedCount > 0 ? completedRevenue / completedCount : 0.0;

  double get completionRate {
    final finalized = completedCount + cancelledCount;
    if (finalized == 0) return 0.0;
    return (completedCount / finalized) * 100;
  }

  static String formatCurrency(double value) =>
      'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';

  @override
  List<Object?> get props => [
    period,
    completedRevenue,
    projectedRevenue,
    completedCount,
    activeCount,
    cancelledCount,
    appPaymentRevenue,
    inPersonPaymentRevenue,
    lastSevenDays,
    completedAppointments,
  ];
}

class FinancialSummaryCalculator {
  FinancialSummaryCalculator._();

  static const _weekdayShort = {
    DateTime.monday: 'Seg',
    DateTime.tuesday: 'Ter',
    DateTime.wednesday: 'Qua',
    DateTime.thursday: 'Qui',
    DateTime.friday: 'Sex',
    DateTime.saturday: 'Sáb',
    DateTime.sunday: 'Dom',
  };

  static FinancialSummaryEntity calculate(
    List<AppointmentEntity> appointments, {
    required FinancialPeriod period,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);

    final inPeriod = appointments
        .where((a) => _matchesPeriod(a.scheduledDate, period, today))
        .toList();

    double completedRevenue = 0;
    double projectedRevenue = 0;
    double appPaymentRevenue = 0;
    double inPersonPaymentRevenue = 0;
    int completedCount = 0;
    int activeCount = 0;
    int cancelledCount = 0;
    final completedList = <AppointmentEntity>[];

    for (final appt in inPeriod) {
      if (appt.status == BookingStatus.completed) {
        completedRevenue += appt.totalPrice;
        completedCount++;
        completedList.add(appt);
        if (appt.paymentMethod == 'app') {
          appPaymentRevenue += appt.totalPrice;
        } else {
          inPersonPaymentRevenue += appt.totalPrice;
        }
      } else if (appt.status == BookingStatus.cancelled) {
        cancelledCount++;
      } else if (appt.status.isActive) {
        projectedRevenue += appt.totalPrice;
        activeCount++;
      }
    }

    completedList.sort((a, b) {
      final dateCmp = b.scheduledDate.compareTo(a.scheduledDate);
      if (dateCmp != 0) return dateCmp;
      return b.scheduledTime.compareTo(a.scheduledTime);
    });

    final lastSevenDays = List.generate(7, (index) {
      final day = today.subtract(Duration(days: 6 - index));
      final dayTotal = appointments
          .where(
            (a) =>
                a.status == BookingStatus.completed && a.isScheduledOn(day),
          )
          .fold<double>(0.0, (sum, a) => sum + a.totalPrice);
      return DailyRevenuePoint(
        date: day,
        label: _weekdayShort[day.weekday] ?? '',
        amount: dayTotal,
      );
    });

    return FinancialSummaryEntity(
      period: period,
      completedRevenue: completedRevenue,
      projectedRevenue: projectedRevenue,
      completedCount: completedCount,
      activeCount: activeCount,
      cancelledCount: cancelledCount,
      appPaymentRevenue: appPaymentRevenue,
      inPersonPaymentRevenue: inPersonPaymentRevenue,
      lastSevenDays: lastSevenDays,
      completedAppointments: completedList,
    );
  }

  static bool _matchesPeriod(
    DateTime date,
    FinancialPeriod period,
    DateTime today,
  ) {
    final day = DateTime(date.year, date.month, date.day);
    return switch (period) {
      FinancialPeriod.today => day == today,
      FinancialPeriod.week =>
        !day.isBefore(today.subtract(const Duration(days: 6))) &&
            !day.isAfter(today),
      FinancialPeriod.month =>
        day.year == today.year && day.month == today.month,
      FinancialPeriod.all => true,
    };
  }
}
