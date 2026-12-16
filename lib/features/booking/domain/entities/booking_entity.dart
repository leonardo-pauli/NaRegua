import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/domain/entities/barber_service.dart';
import 'package:barber_flow/features/home/domain/entities/team_member.dart';

enum BookingStatus {
  pending,
  confirmed,
  inProgress,
  completed,
  cancelled,
  noShow;

  String get label {
    switch (this) {
      case BookingStatus.pending:
        return 'Aguardando confirmação';
      case BookingStatus.confirmed:
        return 'Confirmado';
      case BookingStatus.inProgress:
        return 'Em atendimento';
      case BookingStatus.completed:
        return 'Concluído';
      case BookingStatus.cancelled:
        return 'Cancelado';
      case BookingStatus.noShow:
        return 'Não compareceu';
    }
  }

  bool get isActive =>
      this == BookingStatus.pending ||
      this == BookingStatus.confirmed ||
      this == BookingStatus.inProgress;
}

class BookingEntity {
  final String id;
  final BarberShop barberShop;
  final List<BarberService> selectedServices;
  final TeamMember? selectedBarber;
  final bool anyBarber;
  final DateTime? selectedDate;
  final String? selectedTime;
  final String paymentMethod;
  final String? notes;
  final BookingStatus status;

  BookingEntity({
    String? id,
    required this.barberShop,
    List<BarberService>? selectedServices,
    this.selectedBarber,
    this.anyBarber = false,
    this.selectedDate,
    this.selectedTime,
    this.paymentMethod = 'store',
    this.notes,
    this.status = BookingStatus.confirmed,
  }) : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
       selectedServices = List<BarberService>.unmodifiable(
         selectedServices ?? const [],
       );

  BookingEntity copyWith({
    String? id,
    BarberShop? barberShop,
    List<BarberService>? selectedServices,
    TeamMember? selectedBarber,
    bool clearSelectedBarber = false,
    bool? anyBarber,
    DateTime? selectedDate,
    String? selectedTime,
    String? paymentMethod,
    String? notes,
    bool clearNotes = false,
    BookingStatus? status,
  }) {
    return BookingEntity(
      id: id ?? this.id,
      barberShop: barberShop ?? this.barberShop,
      selectedServices: selectedServices ?? this.selectedServices,
      selectedBarber: clearSelectedBarber
          ? null
          : (selectedBarber ?? this.selectedBarber),
      anyBarber: anyBarber ?? this.anyBarber,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTime: selectedTime ?? this.selectedTime,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: clearNotes ? null : (notes ?? this.notes),
      status: status ?? this.status,
    );
  }

  BarberService? get selectedService =>
      selectedServices.isNotEmpty ? selectedServices.first : null;

  double get totalPrice =>
      selectedServices.fold(0.0, (sum, service) => sum + service.price);

  int get totalDurationMinutes => selectedServices.fold(
    0,
    (sum, service) => sum + service.durationMinutes,
  );

  String get formattedTotalDuration {
    final total = totalDurationMinutes;
    if (total <= 0) return 'Estimado';
    if (total < 60) return '$total min';
    final hours = total ~/ 60;
    final mins = total % 60;
    return mins == 0 ? '${hours}h' : '${hours}h ${mins}min';
  }

  String get servicesSummary =>
      selectedServices.map((service) => service.name).join(' + ');

  String get professionalLabel {
    if (selectedBarber != null) return selectedBarber!.name;
    if (anyBarber) return 'Primeiro disponível';
    return barberShop.name;
  }

  bool get isActive => status.isActive;

  DateTime? get scheduledStartDateTime {
    final date = selectedDate;
    final time = selectedTime;
    if (date == null || time == null) return null;
    final parts = time.split(':');
    final hour = parts.length == 2 ? (int.tryParse(parts[0]) ?? 9) : 9;
    final minute = parts.length == 2 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  DateTime? get scheduledEndDateTime {
    final start = scheduledStartDateTime;
    if (start == null) return null;
    final duration = totalDurationMinutes > 0 ? totalDurationMinutes : 30;
    return start.add(Duration(minutes: duration));
  }

  BookingStatus effectiveStatus([DateTime? now]) {
    if (status != BookingStatus.confirmed &&
        status != BookingStatus.inProgress) {
      return status;
    }
    final start = scheduledStartDateTime;
    final end = scheduledEndDateTime;
    if (start == null || end == null) return status;
    final current = now ?? DateTime.now();
    if (!current.isBefore(end)) return BookingStatus.completed;
    if (!current.isBefore(start)) return BookingStatus.inProgress;
    return status;
  }

  /// True when the scheduled start time has passed without barber confirmation.
  bool isOverduePending([DateTime? now]) {
    if (status != BookingStatus.pending) return false;
    final start = scheduledStartDateTime;
    if (start == null) return false;
    return (now ?? DateTime.now()).isAfter(start);
  }

  String statusLabel([DateTime? now]) {
    if (isOverduePending(now)) return 'Sem confirmação • Horário passou';
    return status.label;
  }

  bool canCancelWithPolicy(DateTime now) {
    final minHours = barberShop.cancellationPolicyHours;
    if (minHours <= 0) return true;
    final start = scheduledStartDateTime;
    if (start == null) return true;
    return start.difference(now) >= Duration(hours: minHours);
  }

  /// Enforces the same minimum notice window on rescheduling so clients
  /// cannot bypass the cancellation policy by moving a last-minute slot.
  bool canRescheduleWithPolicy(DateTime now) => canCancelWithPolicy(now);

  BookingEntity copyForRebooking() {
    return BookingEntity(
      barberShop: barberShop,
      selectedServices: List<BarberService>.from(selectedServices),
      selectedBarber: selectedBarber,
      anyBarber: anyBarber,
      paymentMethod: paymentMethod,
      notes: notes,
    );
  }
}
