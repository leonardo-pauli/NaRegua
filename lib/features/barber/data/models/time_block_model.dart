import 'package:barber_flow/features/barber/domain/entities/time_block_entity.dart';

class TimeBlockModel extends TimeBlockEntity {
  const TimeBlockModel({
    required super.id,
    required super.date,
    super.isFullDay,
    super.startTime,
    super.endTime,
    super.professionalName,
    super.reason,
  });

  factory TimeBlockModel.fromEntity(TimeBlockEntity entity) {
    return TimeBlockModel(
      id: entity.id,
      date: entity.date,
      isFullDay: entity.isFullDay,
      startTime: entity.startTime,
      endTime: entity.endTime,
      professionalName: entity.professionalName,
      reason: entity.reason,
    );
  }

  factory TimeBlockModel.fromMap(Map<String, dynamic> map) {
    return TimeBlockModel(
      id: map['id'] as String? ?? '',
      date: _parseDate(map['date']),
      isFullDay: map['isFullDay'] as bool? ?? true,
      startTime: map['startTime'] as String? ?? '09:00',
      endTime: map['endTime'] as String? ?? '18:00',
      professionalName: map['professionalName'] as String? ?? '',
      reason: map['reason'] as String? ?? '',
    );
  }

  static TimeBlockEntity entityFromMap(Map<String, dynamic> map) {
    final model = TimeBlockModel.fromMap(map);
    return TimeBlockEntity(
      id: model.id,
      date: model.date,
      isFullDay: model.isFullDay,
      startTime: model.startTime,
      endTime: model.endTime,
      professionalName: model.professionalName,
      reason: model.reason,
    );
  }

  Map<String, dynamic> toMap() {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');

    return {
      'id': id,
      'date': '$y-$m-$d',
      'isFullDay': isFullDay,
      'startTime': startTime.trim(),
      'endTime': endTime.trim(),
      'professionalName': professionalName.trim(),
      'reason': reason.trim(),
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
