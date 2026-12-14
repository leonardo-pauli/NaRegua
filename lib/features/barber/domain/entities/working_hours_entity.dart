import 'package:equatable/equatable.dart';

class DayWorkingHours extends Equatable {
  final bool isOpen;
  final String openTime;
  final String closeTime;
  final bool hasBreak;
  final String breakStart;
  final String breakEnd;

  const DayWorkingHours({
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
    this.hasBreak = false,
    this.breakStart = '12:00',
    this.breakEnd = '13:00',
  });

  static const List<String> orderedDayKeys = [
    'mon',
    'tue',
    'wed',
    'thu',
    'fri',
    'sat',
    'sun',
  ];

  static const Map<String, String> dayLabels = {
    'mon': 'Segunda-feira',
    'tue': 'Terça-feira',
    'wed': 'Quarta-feira',
    'thu': 'Quinta-feira',
    'fri': 'Sexta-feira',
    'sat': 'Sábado',
    'sun': 'Domingo',
  };

  static const Map<String, String> shortDayLabels = {
    'mon': 'Seg',
    'tue': 'Ter',
    'wed': 'Qua',
    'thu': 'Qui',
    'fri': 'Sex',
    'sat': 'Sáb',
    'sun': 'Dom',
  };

  static Map<String, DayWorkingHours> defaultSchedule() {
    return const {
      'mon': DayWorkingHours(isOpen: true, openTime: '09:00', closeTime: '19:00'),
      'tue': DayWorkingHours(isOpen: true, openTime: '09:00', closeTime: '19:00'),
      'wed': DayWorkingHours(isOpen: true, openTime: '09:00', closeTime: '19:00'),
      'thu': DayWorkingHours(isOpen: true, openTime: '09:00', closeTime: '19:00'),
      'fri': DayWorkingHours(isOpen: true, openTime: '09:00', closeTime: '19:00'),
      'sat': DayWorkingHours(isOpen: true, openTime: '09:00', closeTime: '17:00'),
      'sun': DayWorkingHours(isOpen: false, openTime: '09:00', closeTime: '13:00'),
    };
  }

  static String keyForWeekday(int weekday) {
    return switch (weekday) {
      DateTime.monday => 'mon',
      DateTime.tuesday => 'tue',
      DateTime.wednesday => 'wed',
      DateTime.thursday => 'thu',
      DateTime.friday => 'fri',
      DateTime.saturday => 'sat',
      DateTime.sunday => 'sun',
      _ => 'mon',
    };
  }

  static String dateKeyFor(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static bool isOpenAt(
    Map<String, DayWorkingHours> schedule,
    DateTime now,
  ) {
    final day = schedule[keyForWeekday(now.weekday)];
    if (day == null || !day.isOpen) return false;

    final openMinutes = _parseMinutes(day.openTime);
    final closeMinutes = _parseMinutes(day.closeTime);
    if (openMinutes == null || closeMinutes == null) return false;

    final currentMinutes = now.hour * 60 + now.minute;
    if (currentMinutes < openMinutes || currentMinutes >= closeMinutes) {
      return false;
    }

    if (day.hasBreak) {
      final bStart = _parseMinutes(day.breakStart);
      final bEnd = _parseMinutes(day.breakEnd);
      if (bStart != null &&
          bEnd != null &&
          currentMinutes >= bStart &&
          currentMinutes < bEnd) {
        return false;
      }
    }

    return true;
  }

  static bool resolveEffectiveOpenStatus({
    required Map<String, DayWorkingHours> schedule,
    required bool fallbackIsOpen,
    String? manualOverride,
    String? manualOverrideDate,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final todayKey = dateKeyFor(ref);

    if (manualOverride != null &&
        manualOverride.isNotEmpty &&
        manualOverrideDate == todayKey) {
      if (manualOverride == 'open') return true;
      if (manualOverride == 'closed') return false;
    }

    if (schedule.isNotEmpty) {
      return isOpenAt(schedule, ref);
    }

    return fallbackIsOpen;
  }

  bool get isValidTimeRange {
    if (!isOpen) return true;
    final openMinutes = _parseMinutes(openTime);
    final closeMinutes = _parseMinutes(closeTime);
    if (openMinutes == null || closeMinutes == null) return false;
    if (closeMinutes <= openMinutes) return false;

    if (hasBreak) {
      final bStart = _parseMinutes(breakStart);
      final bEnd = _parseMinutes(breakEnd);
      if (bStart == null || bEnd == null) return false;
      if (bStart <= openMinutes || bEnd >= closeMinutes || bEnd <= bStart) {
        return false;
      }
    }
    return true;
  }

  String get formattedRange {
    if (!isOpen) return 'Fechado';
    if (hasBreak) {
      return '$openTime - $closeTime • Almoço $breakStart - $breakEnd';
    }
    return '$openTime - $closeTime';
  }

  DayWorkingHours copyWith({
    bool? isOpen,
    String? openTime,
    String? closeTime,
    bool? hasBreak,
    String? breakStart,
    String? breakEnd,
  }) {
    return DayWorkingHours(
      isOpen: isOpen ?? this.isOpen,
      openTime: openTime ?? this.openTime,
      closeTime: closeTime ?? this.closeTime,
      hasBreak: hasBreak ?? this.hasBreak,
      breakStart: breakStart ?? this.breakStart,
      breakEnd: breakEnd ?? this.breakEnd,
    );
  }

  static int? _parseMinutes(String time) {
    final parts = time.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return hour * 60 + minute;
  }

  @override
  List<Object?> get props => [
    isOpen,
    openTime,
    closeTime,
    hasBreak,
    breakStart,
    breakEnd,
  ];
}
