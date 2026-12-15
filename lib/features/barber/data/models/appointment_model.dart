import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';

class AppointmentModel extends AppointmentEntity {
  const AppointmentModel({
    required super.id,
    required super.barberShopId,
    required super.barberShopName,
    required super.clientId,
    required super.clientName,
    super.clientPhone,
    required super.servicesSummary,
    required super.totalPrice,
    required super.totalDurationMinutes,
    required super.scheduledDate,
    required super.scheduledTime,
    super.professionalName,
    super.paymentMethod,
    super.notes,
    super.status,
    super.reviewed,
    super.reviewDismissed,
  });

  factory AppointmentModel.fromEntity(AppointmentEntity entity) {
    return AppointmentModel(
      id: entity.id,
      barberShopId: entity.barberShopId,
      barberShopName: entity.barberShopName,
      clientId: entity.clientId,
      clientName: entity.clientName,
      clientPhone: entity.clientPhone,
      servicesSummary: entity.servicesSummary,
      totalPrice: entity.totalPrice,
      totalDurationMinutes: entity.totalDurationMinutes,
      scheduledDate: entity.scheduledDate,
      scheduledTime: entity.scheduledTime,
      professionalName: entity.professionalName,
      paymentMethod: entity.paymentMethod,
      notes: entity.notes,
      status: entity.status,
      reviewed: entity.reviewed,
      reviewDismissed: entity.reviewDismissed,
    );
  }

  factory AppointmentModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final parsedDate = _parseDate(map['scheduledDate']);
    final statusName = map['status'] as String? ?? 'pending';
    final status = BookingStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => BookingStatus.pending,
    );

    return AppointmentModel(
      id: (map['id'] as String?) ?? documentId ?? '',
      barberShopId: map['barberShopId'] as String? ?? '',
      barberShopName: map['barberShopName'] as String? ?? '',
      clientId: map['clientId'] as String? ?? '',
      clientName: map['clientName'] as String? ?? 'Cliente',
      clientPhone: map['clientPhone'] as String? ?? '',
      servicesSummary: map['servicesSummary'] as String? ?? '',
      totalPrice: (map['totalPrice'] as num?)?.toDouble() ?? 0.0,
      totalDurationMinutes: (map['totalDurationMinutes'] as num?)?.toInt() ?? 0,
      scheduledDate: parsedDate,
      scheduledTime: map['scheduledTime'] as String? ?? '09:00',
      professionalName: map['professionalName'] as String? ?? '',
      paymentMethod: map['paymentMethod'] as String? ?? 'store',
      notes: map['notes'] as String? ?? '',
      status: status,
      reviewed: map['reviewed'] == true,
      reviewDismissed: map['reviewDismissed'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    final y = scheduledDate.year.toString().padLeft(4, '0');
    final m = scheduledDate.month.toString().padLeft(2, '0');
    final d = scheduledDate.day.toString().padLeft(2, '0');

    return {
      'id': id,
      'barberShopId': barberShopId,
      'barberShopName': barberShopName,
      'clientId': clientId,
      'clientName': clientName.trim(),
      'clientPhone': clientPhone.trim(),
      'servicesSummary': servicesSummary.trim(),
      'totalPrice': totalPrice,
      'totalDurationMinutes': totalDurationMinutes,
      'scheduledDate': '$y-$m-$d',
      'scheduledTime': scheduledTime.trim(),
      'professionalName': professionalName.trim(),
      'paymentMethod': paymentMethod,
      'notes': notes.trim(),
      'status': status.name,
      'reviewed': reviewed,
      'reviewDismissed': reviewDismissed,
    };
  }

  static DateTime _parseDate(dynamic raw) {
    if (raw is String && raw.isNotEmpty) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) {
        return DateTime(parsed.year, parsed.month, parsed.day);
      }
    }
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
}
