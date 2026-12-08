import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';

class SlotAvailability {
  SlotAvailability._();

  static int? parseMinutes(String time) {
    final parts = time.trim().split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return hour * 60 + minute;
  }

  static bool intervalsOverlap(int startA, int endA, int startB, int endB) {
    return startA < endB && startB < endA;
  }

  static Set<String> getUnavailableSlots({
    required List<String> allSlots,
    required DateTime selectedDate,
    required int requestedDurationMinutes,
    required List<AppointmentEntity> appointments,
    required bool isSoloBarber,
    String? selectedProfessionalName,
    List<String> teamMemberNames = const [],
    String? ignoreAppointmentId,
    DateTime? now,
  }) {
    final currentNow = now ?? DateTime.now();
    final isToday = selectedDate.year == currentNow.year &&
        selectedDate.month == currentNow.month &&
        selectedDate.day == currentNow.day;
    final nowMinutes = currentNow.hour * 60 + currentNow.minute;
    final duration = requestedDurationMinutes > 0 ? requestedDurationMinutes : 30;

    final unavailable = <String>{};

    for (final slot in allSlots) {
      final slotStart = parseMinutes(slot);
      if (slotStart == null) continue;

      if (isToday && slotStart <= nowMinutes) {
        unavailable.add(slot);
        continue;
      }

      final hasConflict = findConflict(
            date: selectedDate,
            startTime: slot,
            durationMinutes: duration,
            appointments: appointments,
            isSoloBarber: isSoloBarber,
            professionalName: selectedProfessionalName,
            teamMemberNames: teamMemberNames,
            ignoreAppointmentId: ignoreAppointmentId,
          ) !=
          null;

      if (hasConflict) {
        unavailable.add(slot);
      }
    }

    return unavailable;
  }

  static AppointmentEntity? findConflict({
    required DateTime date,
    required String startTime,
    required int durationMinutes,
    required List<AppointmentEntity> appointments,
    required bool isSoloBarber,
    String? professionalName,
    List<String> teamMemberNames = const [],
    String? ignoreAppointmentId,
  }) {
    final reqStart = parseMinutes(startTime);
    if (reqStart == null) return null;
    final reqEnd = reqStart + (durationMinutes > 0 ? durationMinutes : 30);

    final dayActive = appointments.where((appt) {
      if (!appt.isActive) return false;
      if (ignoreAppointmentId != null && appt.id == ignoreAppointmentId) {
        return false;
      }
      return appt.isScheduledOn(date);
    });

    final overlapping = <AppointmentEntity>[];
    for (final appt in dayActive) {
      final apptStart = parseMinutes(appt.scheduledTime);
      if (apptStart == null) continue;
      final apptDuration =
          appt.totalDurationMinutes > 0 ? appt.totalDurationMinutes : 30;
      final apptEnd = apptStart + apptDuration;

      if (intervalsOverlap(reqStart, reqEnd, apptStart, apptEnd)) {
        overlapping.add(appt);
      }
    }

    if (overlapping.isEmpty) return null;

    if (isSoloBarber || teamMemberNames.isEmpty) {
      return overlapping.first;
    }

    final targetProf = professionalName?.trim().toLowerCase();
    if (targetProf != null && targetProf.isNotEmpty) {
      for (final appt in overlapping) {
        final apptProf = appt.professionalName.trim().toLowerCase();
        final isUnassigned =
            apptProf.isEmpty || apptProf == 'primeiro disponível';
        if (apptProf == targetProf || isUnassigned) {
          return appt;
        }
      }
      return null;
    }

    // "Sem preferência": blocked only when all active team members are busy
    if (overlapping.length >= teamMemberNames.length) {
      return overlapping.first;
    }
    return null;
  }
}
