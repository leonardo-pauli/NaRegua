import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:flutter/material.dart';

class WorkingHoursEditor extends StatelessWidget {
  final Map<String, DayWorkingHours> schedule;
  final ValueChanged<Map<String, DayWorkingHours>> onChanged;

  const WorkingHoursEditor({
    super.key,
    required this.schedule,
    required this.onChanged,
  });

  TimeOfDay _parseTime(String value) {
    final parts = value.split(':');
    final hour = int.tryParse(parts.first) ?? 9;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _pickTime(
    BuildContext context,
    String dayKey,
    DayWorkingHours current,
    bool isOpenTime,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _parseTime(isOpenTime ? current.openTime : current.closeTime),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked == null) return;

    final updated = Map<String, DayWorkingHours>.from(schedule);
    final formatted = _formatTime(picked);
    updated[dayKey] = isOpenTime
        ? current.copyWith(openTime: formatted)
        : current.copyWith(closeTime: formatted);
    onChanged(updated);
  }

  void _toggleDay(String dayKey, DayWorkingHours current, bool value) {
    final updated = Map<String, DayWorkingHours>.from(schedule);
    updated[dayKey] = current.copyWith(isOpen: value);
    onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: DayWorkingHours.orderedDayKeys.map((key) {
        final day = schedule[key] ?? DayWorkingHours.defaultSchedule()[key]!;
        final label = DayWorkingHours.dayLabels[key] ?? key;
        final isInvalid = day.isOpen && !day.isValidTimeRange;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isInvalid
                  ? Colors.red.shade400
                  : day.isOpen
                  ? AppColors.darkNavy.withValues(alpha: 0.14)
                  : Colors.grey.shade200,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: day.isOpen
                            ? AppColors.darkNavy
                            : AppColors.textGray,
                      ),
                    ),
                  ),
                  Text(
                    day.isOpen ? 'Aberto' : 'Fechado',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: day.isOpen
                          ? Colors.green.shade700
                          : AppColors.textGray,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Switch(
                    value: day.isOpen,
                    activeThumbColor: AppColors.white,
                    activeTrackColor: AppColors.darkNavy,
                    onChanged: (val) => _toggleDay(key, day, val),
                  ),
                ],
              ),
              if (day.isOpen) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _TimeChipButton(
                        label: 'Abre',
                        time: day.openTime,
                        onTap: () => _pickTime(context, key, day, true),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'até',
                        style: TextStyle(
                          color: AppColors.textGray,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _TimeChipButton(
                        label: 'Fecha',
                        time: day.closeTime,
                        onTap: () => _pickTime(context, key, day, false),
                      ),
                    ),
                  ],
                ),
                if (isInvalid)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'O horário de fechamento deve ser após a abertura.',
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _TimeChipButton extends StatelessWidget {
  final String label;
  final String time;
  final VoidCallback onTap;

  const _TimeChipButton({
    required this.label,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.inputFill,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textGray,
                  fontSize: 12,
                ),
              ),
              Row(
                children: [
                  Text(
                    time,
                    style: const TextStyle(
                      color: AppColors.darkNavy,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: AppColors.primaryOrange,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
