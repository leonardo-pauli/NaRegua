import 'package:flutter/material.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/booking/domain/utils/slot_availability.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';

class BarberScheduleTab extends StatelessWidget {
  final BarberShop barberShop;
  final DateTime selectedDate;
  final String? selectedTimeSlot;
  final Function(DateTime) onDateChanged;
  final Function(String) onTimeSlotChanged;

  const BarberScheduleTab({
    super.key,
    required this.barberShop,
    required this.selectedDate,
    required this.selectedTimeSlot,
    required this.onDateChanged,
    required this.onTimeSlotChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = context.isDarkMode;
    final dateString =
        "${selectedDate.day} de ${_getMonthName(selectedDate.month)} ${selectedDate.year}";
    final daySlots = barberShop.slotsForDate(selectedDate);
    final isClosedDay = !barberShop.isOpenOnDate(selectedDate);
    final unavailableSlots = SlotAvailability.getUnavailableSlots(
      allSlots: daySlots,
      selectedDate: selectedDate,
      requestedDurationMinutes: 30,
      appointments: const [],
      timeBlocks: barberShop.timeBlocks,
      isSoloBarber: barberShop.isSoloBarber,
      teamMemberNames: barberShop.team.map((m) => m.name).toList(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime.now(),
                lastDate: DateTime(DateTime.now().year + 2),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: isDark
                          ? const ColorScheme.dark(
                              primary: AppColors.primaryOrange,
                              onPrimary: Colors.white,
                              surface: AppColors.darkSurface,
                              onSurface: AppColors.darkTextPrimary,
                            )
                          : const ColorScheme.light(
                              primary: AppColors.darkNavy,
                              onPrimary: Colors.white,
                              onSurface: AppColors.darkNavy,
                            ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null && picked != selectedDate) {
                onDateChanged(picked);
              }
            },
            borderRadius: AppRadius.control,
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: 10.0,
                horizontal: 12.0,
              ),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: AppRadius.control,
                border: Border.all(color: palette.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_month,
                    color: palette.brandOrange,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    dateString,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: palette.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Horários Disponíveis',
          style: AppTheme.displayStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        if (daySlots.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                isClosedDay
                    ? 'A barbearia está fechada nesta data.'
                    : 'Nenhum horário disponível para esta data.',
                style: TextStyle(color: palette.textSecondary),
              ),
            ),
          )
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: daySlots.map((time) {
              final isUnavailable = unavailableSlots.contains(time);
              final isSelected = !isUnavailable && selectedTimeSlot == time;
              return Material(
                color: isUnavailable
                    ? palette.surfaceElevated
                    : isSelected
                    ? AppColors.primaryOrange
                    : palette.surface,
                borderRadius: AppRadius.chip,
                child: InkWell(
                  onTap: isUnavailable ? null : () => onTimeSlotChanged(time),
                  borderRadius: AppRadius.chip,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 84,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.chip,
                      border: Border.all(
                        color: isUnavailable
                            ? palette.border.withValues(alpha: 0.6)
                            : isSelected
                            ? AppColors.primaryOrange
                            : palette.border,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      time,
                      style: TextStyle(
                        color: isUnavailable
                            ? palette.textMuted
                            : isSelected
                            ? Colors.white
                            : palette.textPrimary,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w600,
                        decoration: isUnavailable
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Fev',
      'Mar',
      'Abr',
      'Mai',
      'Jun',
      'Jul',
      'Ago',
      'Set',
      'Out',
      'Nov',
      'Dez',
    ];
    return months[month - 1];
  }
}
