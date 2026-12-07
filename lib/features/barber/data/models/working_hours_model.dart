import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';

class DayWorkingHoursModel extends DayWorkingHours {
  const DayWorkingHoursModel({
    required super.isOpen,
    required super.openTime,
    required super.closeTime,
    super.hasBreak,
    super.breakStart,
    super.breakEnd,
  });

  factory DayWorkingHoursModel.fromEntity(DayWorkingHours entity) {
    return DayWorkingHoursModel(
      isOpen: entity.isOpen,
      openTime: entity.openTime,
      closeTime: entity.closeTime,
      hasBreak: entity.hasBreak,
      breakStart: entity.breakStart,
      breakEnd: entity.breakEnd,
    );
  }

  factory DayWorkingHoursModel.fromMap(Map<String, dynamic> map) {
    return DayWorkingHoursModel(
      isOpen: map['isOpen'] as bool? ?? false,
      openTime: map['openTime'] as String? ?? '09:00',
      closeTime: map['closeTime'] as String? ?? '19:00',
      hasBreak: map['hasBreak'] as bool? ?? false,
      breakStart: map['breakStart'] as String? ?? '12:00',
      breakEnd: map['breakEnd'] as String? ?? '13:00',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'isOpen': isOpen,
      'openTime': openTime,
      'closeTime': closeTime,
      'hasBreak': hasBreak,
      'breakStart': breakStart,
      'breakEnd': breakEnd,
    };
  }
}
