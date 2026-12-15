import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/time_block_entity.dart';
import 'package:barber_flow/features/booking/domain/utils/slot_availability.dart';
import 'package:flutter/material.dart';

class RescheduleResult {
  final DateTime newDate;
  final String newTime;

  const RescheduleResult({required this.newDate, required this.newTime});
}

class RescheduleAppointmentSheet extends StatefulWidget {
  final AppointmentEntity appointment;
  final BarberProfileEntity? profile;
  final List<AppointmentEntity> existingAppointments;

  const RescheduleAppointmentSheet({
    super.key,
    required this.appointment,
    this.profile,
    this.existingAppointments = const [],
  });

  static Future<RescheduleResult?> show(
    BuildContext context, {
    required AppointmentEntity appointment,
    BarberProfileEntity? profile,
    List<AppointmentEntity> existingAppointments = const [],
  }) {
    return showModalBottomSheet<RescheduleResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RescheduleAppointmentSheet(
        appointment: appointment,
        profile: profile,
        existingAppointments: existingAppointments,
      ),
    );
  }

  @override
  State<RescheduleAppointmentSheet> createState() =>
      _RescheduleAppointmentSheetState();
}

class _RescheduleAppointmentSheetState
    extends State<RescheduleAppointmentSheet> {
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final current = DateTime(
      widget.appointment.scheduledDate.year,
      widget.appointment.scheduledDate.month,
      widget.appointment.scheduledDate.day,
    );
    _selectedDate = current.isBefore(today) ? today : current;

    final parsedMin = SlotAvailability.parseMinutes(
      widget.appointment.scheduledTime,
    );
    if (parsedMin != null) {
      _selectedTime = TimeOfDay(
        hour: parsedMin ~/ 60,
        minute: parsedMin % 60,
      );
    } else {
      _selectedTime = const TimeOfDay(hour: 10, minute: 0);
    }
  }

  String _formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  AppointmentEntity? get _currentConflict {
    if (widget.existingAppointments.isEmpty) return null;
    final teamNames = (widget.profile?.team ?? const [])
        .where((m) => m.isActive)
        .map((m) => m.name)
        .toList();
    return SlotAvailability.findConflict(
      date: _selectedDate,
      startTime: _formatTime(_selectedTime),
      durationMinutes: widget.appointment.totalDurationMinutes,
      appointments: widget.existingAppointments,
      isSoloBarber: widget.profile?.isSoloBarber ?? true,
      professionalName: widget.appointment.professionalName.isEmpty
          ? null
          : widget.appointment.professionalName,
      teamMemberNames: teamNames,
      ignoreAppointmentId: widget.appointment.id,
    );
  }

  TimeBlockEntity? get _currentTimeBlock {
    final blocks = widget.profile?.timeBlocks ?? const <TimeBlockEntity>[];
    if (blocks.isEmpty) return null;
    final teamNames = (widget.profile?.team ?? const [])
        .where((m) => m.isActive)
        .map((m) => m.name)
        .toList();
    return SlotAvailability.findTimeBlockConflict(
      date: _selectedDate,
      startTime: _formatTime(_selectedTime),
      durationMinutes: widget.appointment.totalDurationMinutes,
      timeBlocks: blocks,
      isSoloBarber: widget.profile?.isSoloBarber ?? true,
      professionalName: widget.appointment.professionalName.isEmpty
          ? null
          : widget.appointment.professionalName,
      teamMemberNames: teamNames,
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(today) ? today : _selectedDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _onConfirm() {
    if (_currentConflict != null || _currentTimeBlock != null) return;
    Navigator.pop(
      context,
      RescheduleResult(
        newDate: _selectedDate,
        newTime: _formatTime(_selectedTime),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final conflict = _currentConflict;
    final block = _currentTimeBlock;
    final hasConflict = conflict != null || block != null;

    return Material(
      color: palette.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 16, 24, 16 + bottomInset),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: palette.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Remarcar Atendimento',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, color: palette.textSecondary),
                    ),
                  ],
                ),
                Text(
                  '${widget.appointment.clientName} • ${widget.appointment.servicesSummary}',
                  style: TextStyle(
                    fontSize: 13,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Nova data',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Hoje'),
                      selected: _isSameDay(_selectedDate, today),
                      selectedColor: AppColors.primaryOrange,
                      backgroundColor: palette.surfaceElevated,
                      labelStyle: TextStyle(
                        color: _isSameDay(_selectedDate, today)
                            ? AppColors.white
                            : palette.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _selectedDate = today),
                    ),
                    ChoiceChip(
                      label: const Text('Amanhã'),
                      selected: _isSameDay(_selectedDate, tomorrow),
                      selectedColor: AppColors.primaryOrange,
                      backgroundColor: palette.surfaceElevated,
                      labelStyle: TextStyle(
                        color: _isSameDay(_selectedDate, tomorrow)
                            ? AppColors.white
                            : palette.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedDate = tomorrow),
                    ),
                    ActionChip(
                      avatar: Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: palette.brandOrange,
                      ),
                      label: Text(
                        _formatDate(_selectedDate),
                        style: TextStyle(color: palette.textPrimary),
                      ),
                      backgroundColor: palette.surfaceElevated,
                      onPressed: _pickDate,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickTime,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: palette.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Novo horário',
                          style: TextStyle(
                            color: palette.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              _formatTime(_selectedTime),
                              style: TextStyle(
                                color: palette.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.access_time_rounded,
                              color: AppColors.primaryOrange,
                              size: 20,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (hasConflict) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.red.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.event_busy_rounded,
                          color: Colors.red.shade400,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            conflict != null
                                ? 'Conflito com ${conflict.clientName} (${conflict.scheduledTime} • ${conflict.formattedDuration}).'
                                : 'Horário bloqueado (${block!.formattedPeriod}${block.reason.isNotEmpty ? ' • ${block.reason}' : ''}).',
                            style: TextStyle(
                              color: Colors.red.shade300,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                CustomButton(
                  text: 'Confirmar Novo Horário',
                  onPressed: hasConflict ? null : _onConfirm,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
