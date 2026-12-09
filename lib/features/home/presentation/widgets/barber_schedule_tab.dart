import 'package:flutter/material.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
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
                      colorScheme: const ColorScheme.light(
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
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 8.0,
                horizontal: 4.0,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_month,
                    color: AppColors.darkNavy,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    dateString,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.darkNavy,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Horários Disponíveis',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.darkNavy,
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
                style: TextStyle(color: Colors.grey[500]),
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
                    ? Colors.grey[100]
                    : isSelected
                    ? AppColors.darkNavy
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: isUnavailable ? null : () => onTimeSlotChanged(time),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 85,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isUnavailable
                            ? Colors.grey[200]!
                            : isSelected
                            ? AppColors.darkNavy
                            : Colors.grey[300]!,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      time,
                      style: TextStyle(
                        color: isUnavailable
                            ? Colors.grey[400]
                            : isSelected
                            ? Colors.white
                            : AppColors.darkNavy,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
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
