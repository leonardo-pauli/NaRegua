import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:flutter/material.dart';

enum _TimeField { open, close, breakStart, breakEnd }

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
    _TimeField field,
  ) async {
    final initialString = switch (field) {
      _TimeField.open => current.openTime,
      _TimeField.close => current.closeTime,
      _TimeField.breakStart => current.breakStart,
      _TimeField.breakEnd => current.breakEnd,
    };

    final picked = await showTimePicker(
      context: context,
      initialTime: _parseTime(initialString),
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
    updated[dayKey] = switch (field) {
      _TimeField.open => current.copyWith(openTime: formatted),
      _TimeField.close => current.copyWith(closeTime: formatted),
      _TimeField.breakStart => current.copyWith(breakStart: formatted),
      _TimeField.breakEnd => current.copyWith(breakEnd: formatted),
    };
    onChanged(updated);
  }

  void _toggleDay(String dayKey, DayWorkingHours current, bool value) {
    final updated = Map<String, DayWorkingHours>.from(schedule);
    updated[dayKey] = current.copyWith(isOpen: value);
    onChanged(updated);
  }

  void _toggleBreak(String dayKey, DayWorkingHours current, bool value) {
    final updated = Map<String, DayWorkingHours>.from(schedule);
    updated[dayKey] = current.copyWith(hasBreak: value);
    onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: DayWorkingHours.orderedDayKeys.asMap().entries.map((entry) {
          final index = entry.key;
          final key = entry.value;
          final day = schedule[key] ?? DayWorkingHours.defaultSchedule()[key]!;
          final label = DayWorkingHours.dayLabels[key] ?? key;
          final isInvalid = day.isOpen && !day.isValidTimeRange;
          final isLast = index == DayWorkingHours.orderedDayKeys.length - 1;

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isInvalid
                  ? AppColors.error.withValues(alpha: 0.05)
                  : Colors.transparent,
              border: isLast
                  ? null
                  : Border(bottom: BorderSide(color: palette.divider)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: AppTheme.displayStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: day.isOpen
                              ? palette.textPrimary
                              : palette.textMuted,
                        ),
                      ),
                    ),
                  Text(
                    day.isOpen ? 'Aberto' : 'Fechado',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: day.isOpen
                          ? AppColors.success
                          : palette.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Switch(
                    value: day.isOpen,
                    activeThumbColor: AppColors.white,
                    activeTrackColor: AppColors.primaryOrange,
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
                        onTap: () =>
                            _pickTime(context, key, day, _TimeField.open),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'até',
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _TimeChipButton(
                        label: 'Fecha',
                        time: day.closeTime,
                        onTap: () =>
                            _pickTime(context, key, day, _TimeField.close),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () => _toggleBreak(key, day, !day.hasBreak),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.restaurant_outlined,
                          size: 16,
                          color: day.hasBreak
                              ? palette.brandOrange
                              : palette.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Intervalo / Almoço',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: day.hasBreak
                                  ? palette.textPrimary
                                  : palette.textSecondary,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 32,
                          child: Switch(
                            value: day.hasBreak,
                            activeThumbColor: AppColors.white,
                            activeTrackColor: AppColors.primaryOrange,
                            onChanged: (val) => _toggleBreak(key, day, val),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (day.hasBreak) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _TimeChipButton(
                          label: 'Início',
                          time: day.breakStart,
                          onTap: () => _pickTime(
                            context,
                            key,
                            day,
                            _TimeField.breakStart,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          'até',
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _TimeChipButton(
                          label: 'Fim',
                          time: day.breakEnd,
                          onTap: () => _pickTime(
                            context,
                            key,
                            day,
                            _TimeField.breakEnd,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (isInvalid)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      day.hasBreak
                          ? 'Verifique se o almoço está dentro do horário de funcionamento.'
                          : 'O horário de fechamento deve ser após a abertura.',
                      style: TextStyle(
                        color: Colors.red.shade400,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        }).toList(),
      ),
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
    final palette = context.palette;

    return Material(
      color: palette.surfaceElevated,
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
                style: TextStyle(
                  color: palette.textSecondary,
                  fontSize: 12,
                ),
              ),
              Row(
                children: [
                  Text(
                    time,
                    style: TextStyle(
                      color: palette.textPrimary,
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
