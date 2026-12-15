import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/barber/presentation/widgets/working_hours_editor.dart';
import 'package:flutter/material.dart';

class OnboardingStepHours extends StatelessWidget {
  final Map<String, DayWorkingHours> schedule;
  final ValueChanged<Map<String, DayWorkingHours>> onChanged;

  const OnboardingStepHours({
    super.key,
    required this.schedule,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Horários de funcionamento',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Já deixamos um padrão sugerido. Ajuste os dias e horários em que você atende.',
          style: TextStyle(fontSize: 14, color: palette.textSecondary),
        ),
        const SizedBox(height: 20),
        WorkingHoursEditor(schedule: schedule, onChanged: onChanged),
      ],
    );
  }
}
