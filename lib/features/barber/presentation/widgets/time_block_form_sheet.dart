import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_team_member_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/time_block_entity.dart';
import 'package:flutter/material.dart';

class TimeBlockFormSheet extends StatefulWidget {
  final bool isSoloBarber;
  final List<ShopTeamMemberEntity> activeTeam;

  const TimeBlockFormSheet({
    super.key,
    required this.isSoloBarber,
    this.activeTeam = const [],
  });

  static Future<TimeBlockEntity?> show(
    BuildContext context, {
    required bool isSoloBarber,
    List<ShopTeamMemberEntity> activeTeam = const [],
  }) {
    return showModalBottomSheet<TimeBlockEntity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TimeBlockFormSheet(
        isSoloBarber: isSoloBarber,
        activeTeam: activeTeam,
      ),
    );
  }

  @override
  State<TimeBlockFormSheet> createState() => _TimeBlockFormSheetState();
}

class _TimeBlockFormSheetState extends State<TimeBlockFormSheet> {
  final _reasonController = TextEditingController();
  late DateTime _selectedDate;
  bool _isFullDay = true;
  TimeOfDay _startTime = const TimeOfDay(hour: 14, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 16, minute: 0);
  String _professionalName = '';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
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

  bool get _isValidTimeRange {
    if (_isFullDay) return true;
    final startMin = _startTime.hour * 60 + _startTime.minute;
    final endMin = _endTime.hour * 60 + _endTime.minute;
    return endMin > startMin;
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

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  void _onSave() {
    if (!_isValidTimeRange) return;
    final block = TimeBlockEntity(
      id: 'block_${DateTime.now().microsecondsSinceEpoch}',
      date: _selectedDate,
      isFullDay: _isFullDay,
      startTime: _formatTime(_startTime),
      endTime: _formatTime(_endTime),
      professionalName: _professionalName,
      reason: _reasonController.text.trim(),
    );
    Navigator.pop(context, block);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final showTeamSelector = !widget.isSoloBarber && widget.activeTeam.isNotEmpty;

    return Material(
      color: palette.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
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
                        'Novo Bloqueio / Folga',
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
                  const SizedBox(height: 12),
                  Text(
                    'Data',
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
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Dia inteiro (Folga / Feriado)',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Desative para bloquear apenas uma faixa de horário',
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                    value: _isFullDay,
                    activeTrackColor: AppColors.primaryOrange,
                    onChanged: (value) => setState(() => _isFullDay = value),
                  ),
                  if (!_isFullDay) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _TimeBox(
                            label: 'Início',
                            time: _formatTime(_startTime),
                            onTap: () => _pickTime(isStart: true),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'até',
                            style: TextStyle(
                              color: palette.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _TimeBox(
                            label: 'Fim',
                            time: _formatTime(_endTime),
                            onTap: () => _pickTime(isStart: false),
                          ),
                        ),
                      ],
                    ),
                    if (!_isValidTimeRange)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'O horário final deve ser após o horário inicial.',
                          style: TextStyle(
                            color: Colors.red.shade400,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                  if (showTeamSelector) ...[
                    const SizedBox(height: 18),
                    Text(
                      'Aplicar bloqueio para',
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
                          label: const Text('Toda a barbearia'),
                          selected: _professionalName.isEmpty,
                          selectedColor: AppColors.primaryOrange,
                          backgroundColor: palette.surfaceElevated,
                          labelStyle: TextStyle(
                            color: _professionalName.isEmpty
                                ? AppColors.white
                                : palette.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setState(() => _professionalName = ''),
                        ),
                        ...widget.activeTeam.map((member) {
                          final selected = _professionalName == member.name;
                          return ChoiceChip(
                            label: Text(member.name),
                            selected: selected,
                            selectedColor: AppColors.primaryOrange,
                            backgroundColor: palette.surfaceElevated,
                            labelStyle: TextStyle(
                              color: selected
                                  ? AppColors.white
                                  : palette.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) =>
                                setState(() => _professionalName = member.name),
                          );
                        }),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Motivo (opcional)',
                    hintText: 'Ex: Feriado, consulta médica, folga...',
                    controller: _reasonController,
                  ),
                  const SizedBox(height: 22),
                  CustomButton(
                    text: 'Salvar Bloqueio',
                    onPressed: _isValidTimeRange ? _onSave : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeBox extends StatelessWidget {
  final String label;
  final String time;
  final VoidCallback onTap;

  const _TimeBox({
    required this.label,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      color: palette.surfaceElevated,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(color: palette.textSecondary, fontSize: 12),
              ),
              Row(
                children: [
                  Text(
                    time,
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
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
