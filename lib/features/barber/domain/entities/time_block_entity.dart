import 'package:equatable/equatable.dart';

class TimeBlockEntity extends Equatable {
  final String id;
  final DateTime date;
  final bool isFullDay;
  final String startTime;
  final String endTime;
  final String professionalName;
  final String reason;

  const TimeBlockEntity({
    required this.id,
    required this.date,
    this.isFullDay = true,
    this.startTime = '09:00',
    this.endTime = '18:00',
    this.professionalName = '',
    this.reason = '',
  });

  bool isOnDate(DateTime other) =>
      date.year == other.year &&
      date.month == other.month &&
      date.day == other.day;

  bool isUpcomingFrom(DateTime reference) {
    final refDay = DateTime(reference.year, reference.month, reference.day);
    final blockDay = DateTime(date.year, date.month, date.day);
    return !blockDay.isBefore(refDay);
  }

  bool get isValidTimeRange {
    if (isFullDay) return true;
    final start = _parseMinutes(startTime);
    final end = _parseMinutes(endTime);
    if (start == null || end == null) return false;
    return end > start;
  }

  String get formattedDate {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  String get formattedPeriod =>
      isFullDay ? 'Dia inteiro' : '$startTime - $endTime';

  static int? _parseMinutes(String time) {
    final parts = time.trim().split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    if (h < 0 || h > 23 || m < 0 || m > 59) return null;
    return h * 60 + m;
  }

  @override
  List<Object?> get props => [
    id,
    date,
    isFullDay,
    startTime,
    endTime,
    professionalName,
    reason,
  ];
}
