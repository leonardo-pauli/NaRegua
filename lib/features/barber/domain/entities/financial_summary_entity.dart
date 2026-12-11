import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_team_member_entity.dart';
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

class ProfessionalCommissionSummary extends Equatable {
  final String professionalName;
  final int completedCount;
  final double grossRevenue;
  final double commissionPercent;
  final double commissionAmount;
  final double shopNetAmount;

  const ProfessionalCommissionSummary({
    required this.professionalName,
    required this.completedCount,
    required this.grossRevenue,
    required this.commissionPercent,
    required this.commissionAmount,
    required this.shopNetAmount,
  });

  String get formattedPercent {
    final rounded = commissionPercent == commissionPercent.roundToDouble()
        ? commissionPercent.toStringAsFixed(0)
        : commissionPercent.toStringAsFixed(1);
    return '$rounded%';
  }

  @override
  List<Object?> get props => [
    professionalName,
    completedCount,
    grossRevenue,
    commissionPercent,
    commissionAmount,
    shopNetAmount,
  ];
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
  final List<ProfessionalCommissionSummary> professionalCommissions;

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
    this.professionalCommissions = const [],
  });

  double get totalCommissionPayout => professionalCommissions.fold<double>(
    0.0,
    (sum, item) => sum + item.commissionAmount,
  );

  double get shopNetRevenue =>
      (completedRevenue - totalCommissionPayout).clamp(0.0, double.infinity);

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
    professionalCommissions,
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
    List<ShopTeamMemberEntity> team = const [],
    String? professionalFilter,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final normalizedFilter = professionalFilter?.trim().toLowerCase();

    final matchingProfessional = normalizedFilter == null ||
            normalizedFilter.isEmpty
        ? appointments
        : appointments
            .where(
              (a) => a.professionalName.trim().toLowerCase() == normalizedFilter,
            )
            .toList();

    final inPeriod = matchingProfessional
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
        if (appt.paymentMethod == 'app' || appt.paymentMethod == 'pix') {
          appPaymentRevenue += appt.totalPrice;
        } else {
          inPersonPaymentRevenue += appt.totalPrice;
        }
      } else if (appt.status == BookingStatus.cancelled ||
          appt.status == BookingStatus.noShow) {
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
      final dayTotal = matchingProfessional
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

    final professionalCommissions = _buildProfessionalCommissions(
      completedList,
      team: team,
    );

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
      professionalCommissions: professionalCommissions,
    );
  }

  static List<ProfessionalCommissionSummary> _buildProfessionalCommissions(
    List<AppointmentEntity> completedAppointments, {
    required List<ShopTeamMemberEntity> team,
  }) {
    final teamCommissionByKey = <String, ({String name, double percent})>{};
    for (final member in team) {
      final key = member.name.trim().toLowerCase();
      if (key.isEmpty) continue;
      teamCommissionByKey[key] = (
        name: member.name.trim(),
        percent: member.commissionPercent.clamp(0.0, 100.0),
      );
    }

    final grouped = <String, ({String displayName, int count, double gross})>{};
    for (final appt in completedAppointments) {
      final rawName = appt.professionalName.trim();
      final key = rawName.isEmpty ? '__unassigned__' : rawName.toLowerCase();
      final displayName = rawName.isEmpty
          ? 'Sem profissional definido'
          : (teamCommissionByKey[key]?.name ?? rawName);

      final prev = grouped[key];
      grouped[key] = (
        displayName: displayName,
        count: (prev?.count ?? 0) + 1,
        gross: (prev?.gross ?? 0.0) + appt.totalPrice,
      );
    }

    // Include active team members with 0 appointments in the period so owners
    // see the full team breakdown when viewing "Todos".
    for (final member in team.where((m) => m.isActive)) {
      final key = member.name.trim().toLowerCase();
      if (key.isNotEmpty && !grouped.containsKey(key)) {
        grouped[key] = (displayName: member.name.trim(), count: 0, gross: 0.0);
      }
    }

    final result = grouped.entries.map((entry) {
      final percent = teamCommissionByKey[entry.key]?.percent ?? 0.0;
      final gross = entry.value.gross;
      final commission = gross * (percent / 100.0);
      final net = gross - commission;

      return ProfessionalCommissionSummary(
        professionalName: entry.value.displayName,
        completedCount: entry.value.count,
        grossRevenue: gross,
        commissionPercent: percent,
        commissionAmount: commission,
        shopNetAmount: net,
      );
    }).toList();

    result.sort((a, b) {
      final revCmp = b.grossRevenue.compareTo(a.grossRevenue);
      if (revCmp != 0) return revCmp;
      return a.professionalName.compareTo(b.professionalName);
    });

    return result;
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
