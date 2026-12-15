import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:equatable/equatable.dart';

class AppointmentEntity extends Equatable {
  final String id;
  final String barberShopId;
  final String barberShopName;
  final String clientId;
  final String clientName;
  final String clientPhone;
  final String servicesSummary;
  final double totalPrice;
  final int totalDurationMinutes;
  final DateTime scheduledDate;
  final String scheduledTime;
  final String professionalName;
  final String paymentMethod;
  final String notes;
  final BookingStatus status;
  final bool reviewed;
  final bool reviewDismissed;

  const AppointmentEntity({
    required this.id,
    required this.barberShopId,
    required this.barberShopName,
    required this.clientId,
    required this.clientName,
    this.clientPhone = '',
    required this.servicesSummary,
    required this.totalPrice,
    required this.totalDurationMinutes,
    required this.scheduledDate,
    required this.scheduledTime,
    this.professionalName = '',
    this.paymentMethod = 'store',
    this.notes = '',
    this.status = BookingStatus.pending,
    this.reviewed = false,
    this.reviewDismissed = false,
  });

  bool get isActive => status.isActive;

  DateTime get scheduledStartDateTime {
    final parts = scheduledTime.split(':');
    final hour = parts.length == 2 ? (int.tryParse(parts[0]) ?? 9) : 9;
    final minute = parts.length == 2 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return DateTime(
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
      hour,
      minute,
    );
  }

  DateTime get scheduledEndDateTime {
    final duration = totalDurationMinutes > 0 ? totalDurationMinutes : 30;
    return scheduledStartDateTime.add(Duration(minutes: duration));
  }

  /// Automatically resolves time-driven status transitions:
  /// - `confirmed` -> `inProgress` once [scheduledStartDateTime] is reached
  /// - `confirmed` / `inProgress` -> `completed` once [scheduledEndDateTime] passes
  BookingStatus effectiveStatus([DateTime? now]) {
    if (status != BookingStatus.confirmed &&
        status != BookingStatus.inProgress) {
      return status;
    }
    final current = now ?? DateTime.now();
    if (!current.isBefore(scheduledEndDateTime)) {
      return BookingStatus.completed;
    }
    if (!current.isBefore(scheduledStartDateTime)) {
      return BookingStatus.inProgress;
    }
    return status;
  }

  AppointmentEntity withEffectiveStatus([DateTime? now]) {
    final resolved = effectiveStatus(now);
    return resolved == status ? this : copyWith(status: resolved);
  }

  /// True when the scheduled start time has passed while still awaiting
  /// barber confirmation.
  bool isOverduePending([DateTime? now]) {
    if (status != BookingStatus.pending) return false;
    final current = now ?? DateTime.now();
    return current.isAfter(scheduledStartDateTime);
  }

  /// True when an active appointment has already passed its scheduled start.
  bool isPastScheduledTime([DateTime? now]) {
    if (!isActive) return false;
    final current = now ?? DateTime.now();
    return current.isAfter(scheduledStartDateTime);
  }

  String statusLabel([DateTime? now]) {
    if (isOverduePending(now)) return 'Sem confirmação • Expirado';
    return status.label;
  }

  bool isEligibleForReview(DateTime now) {
    if (status == BookingStatus.cancelled || status == BookingStatus.noShow) {
      return false;
    }
    if (reviewed || reviewDismissed) return false;
    if (status == BookingStatus.completed) return true;
    return !now.isBefore(scheduledEndDateTime);
  }

  BookingStatus? get nextStatus {
    return switch (status) {
      BookingStatus.pending => BookingStatus.confirmed,
      BookingStatus.confirmed => null,
      BookingStatus.inProgress => BookingStatus.completed,
      BookingStatus.completed => null,
      BookingStatus.cancelled => null,
      BookingStatus.noShow => null,
    };
  }

  String? get nextActionLabel {
    return switch (status) {
      BookingStatus.pending => 'Confirmar',
      BookingStatus.confirmed => null,
      BookingStatus.inProgress => 'Concluir agora',
      BookingStatus.completed => null,
      BookingStatus.cancelled => null,
      BookingStatus.noShow => null,
    };
  }

  bool get canCancel => status.isActive;

  bool isScheduledOn(DateTime date) {
    return scheduledDate.year == date.year &&
        scheduledDate.month == date.month &&
        scheduledDate.day == date.day;
  }

  bool isUpcomingFrom(DateTime date) {
    final dayStart = DateTime(date.year, date.month, date.day);
    final apptDay = DateTime(
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
    );
    return !apptDay.isBefore(dayStart);
  }

  String get formattedDate {
    final d = scheduledDate.day.toString().padLeft(2, '0');
    final m = scheduledDate.month.toString().padLeft(2, '0');
    return '$d/$m/${scheduledDate.year}';
  }

  String get formattedDuration {
    if (totalDurationMinutes <= 0) return 'Estimado';
    if (totalDurationMinutes < 60) return '$totalDurationMinutes min';
    final hours = totalDurationMinutes ~/ 60;
    final mins = totalDurationMinutes % 60;
    return mins == 0 ? '${hours}h' : '${hours}h ${mins}min';
  }

  String get formattedPrice =>
      'R\$ ${totalPrice.toStringAsFixed(2).replaceAll('.', ',')}';

  AppointmentEntity copyWith({
    String? id,
    String? barberShopId,
    String? barberShopName,
    String? clientId,
    String? clientName,
    String? clientPhone,
    String? servicesSummary,
    double? totalPrice,
    int? totalDurationMinutes,
    DateTime? scheduledDate,
    String? scheduledTime,
    String? professionalName,
    String? paymentMethod,
    String? notes,
    BookingStatus? status,
    bool? reviewed,
    bool? reviewDismissed,
  }) {
    return AppointmentEntity(
      id: id ?? this.id,
      barberShopId: barberShopId ?? this.barberShopId,
      barberShopName: barberShopName ?? this.barberShopName,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      clientPhone: clientPhone ?? this.clientPhone,
      servicesSummary: servicesSummary ?? this.servicesSummary,
      totalPrice: totalPrice ?? this.totalPrice,
      totalDurationMinutes: totalDurationMinutes ?? this.totalDurationMinutes,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      professionalName: professionalName ?? this.professionalName,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      reviewed: reviewed ?? this.reviewed,
      reviewDismissed: reviewDismissed ?? this.reviewDismissed,
    );
  }

  @override
  List<Object?> get props => [
    id,
    barberShopId,
    barberShopName,
    clientId,
    clientName,
    clientPhone,
    servicesSummary,
    totalPrice,
    totalDurationMinutes,
    scheduledDate,
    scheduledTime,
    professionalName,
    paymentMethod,
    notes,
    status,
    reviewed,
    reviewDismissed,
  ];
}
