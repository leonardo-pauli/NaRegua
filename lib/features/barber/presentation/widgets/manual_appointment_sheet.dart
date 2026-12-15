import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_service_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_team_member_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/time_block_entity.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/domain/utils/slot_availability.dart';
import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class ManualAppointmentSheet extends StatefulWidget {
  final String barberShopId;
  final BarberProfileEntity? profile;
  final List<AppointmentEntity> existingAppointments;

  const ManualAppointmentSheet({
    super.key,
    required this.barberShopId,
    this.profile,
    this.existingAppointments = const [],
  });

  static Future<AppointmentEntity?> show(
    BuildContext context, {
    required String barberShopId,
    BarberProfileEntity? profile,
    List<AppointmentEntity> existingAppointments = const [],
  }) {
    return showModalBottomSheet<AppointmentEntity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ManualAppointmentSheet(
        barberShopId: barberShopId,
        profile: profile,
        existingAppointments: existingAppointments,
      ),
    );
  }

  @override
  State<ManualAppointmentSheet> createState() => _ManualAppointmentSheetState();
}

class _ManualAppointmentSheetState extends State<ManualAppointmentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _clientNameController = TextEditingController();
  final _clientPhoneController = TextEditingController();
  final _customServiceController = TextEditingController();
  final _customPriceController = TextEditingController(text: '40,00');
  final _customDurationController = TextEditingController(text: '30');
  final _notesController = TextEditingController();

  final _phoneFormatter = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {'#': RegExp(r'[0-9]')},
  );

  late final List<ShopServiceEntity> _activeServices;
  late final List<ShopTeamMemberEntity> _activeTeam;
  final Set<String> _selectedServiceIds = {};
  late bool _useCustomService;
  String? _selectedProfessionalName;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  String _paymentMethod = 'person';

  @override
  void initState() {
    super.initState();
    _activeServices = (widget.profile?.services ?? const [])
        .where((s) => s.isActive)
        .toList();
    _activeTeam = (widget.profile?.team ?? const [])
        .where((m) => m.isActive)
        .toList();

    _useCustomService = _activeServices.isEmpty;
    if (_activeServices.isNotEmpty) {
      _selectedServiceIds.add(_activeServices.first.id);
    }
    if (!(widget.profile?.isSoloBarber ?? true) && _activeTeam.isNotEmpty) {
      _selectedProfessionalName = _activeTeam.first.name;
    }

    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    final nextSlotMinute = now.minute < 30 ? 30 : 0;
    final nextSlotHour = now.minute < 30 ? now.hour : (now.hour + 1) % 24;
    _selectedTime = TimeOfDay(hour: nextSlotHour, minute: nextSlotMinute);
  }

  @override
  void dispose() {
    _clientNameController.dispose();
    _clientPhoneController.dispose();
    _customServiceController.dispose();
    _customPriceController.dispose();
    _customDurationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  List<ShopServiceEntity> get _selectedServices =>
      _activeServices.where((s) => _selectedServiceIds.contains(s.id)).toList();

  int get _effectiveDurationMinutes {
    if (_useCustomService) {
      return int.tryParse(_customDurationController.text.trim()) ?? 30;
    }
    final total = _selectedServices.fold(
      0,
      (sum, s) => sum + s.durationMinutes,
    );
    return total > 0 ? total : 30;
  }

  AppointmentEntity? get _currentConflict {
    if (widget.existingAppointments.isEmpty) return null;
    return SlotAvailability.findConflict(
      date: _selectedDate,
      startTime: _formatTime(_selectedTime),
      durationMinutes: _effectiveDurationMinutes,
      appointments: widget.existingAppointments,
      isSoloBarber: widget.profile?.isSoloBarber ?? true,
      professionalName: _selectedProfessionalName,
      teamMemberNames: _activeTeam.map((m) => m.name).toList(),
    );
  }

  TimeBlockEntity? get _currentTimeBlock {
    final blocks = widget.profile?.timeBlocks ?? const <TimeBlockEntity>[];
    if (blocks.isEmpty) return null;
    return SlotAvailability.findTimeBlockConflict(
      date: _selectedDate,
      startTime: _formatTime(_selectedTime),
      durationMinutes: _effectiveDurationMinutes,
      timeBlocks: blocks,
      isSoloBarber: widget.profile?.isSoloBarber ?? true,
      professionalName: _selectedProfessionalName,
      teamMemberNames: _activeTeam.map((m) => m.name).toList(),
    );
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

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_currentConflict != null || _currentTimeBlock != null) {
      return;
    }

    String servicesSummary;
    double totalPrice;
    int totalDuration;

    if (_useCustomService) {
      servicesSummary = _customServiceController.text.trim();
      totalPrice =
          double.tryParse(
            _customPriceController.text.trim().replaceAll(',', '.'),
          ) ??
          0.0;
      totalDuration =
          int.tryParse(_customDurationController.text.trim()) ?? 30;
    } else {
      final selected = _selectedServices;
      if (selected.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Selecione pelo menos um serviço.'),
            backgroundColor: Colors.red.shade700,
          ),
        );
        return;
      }
      servicesSummary = selected.map((s) => s.name).join(' + ');
      totalPrice = selected.fold(0.0, (sum, s) => sum + s.price);
      totalDuration = selected.fold(0, (sum, s) => sum + s.durationMinutes);
    }

    final phoneDigits = _clientPhoneController.text.replaceAll(
      RegExp(r'\D'),
      '',
    );
    final formattedPhone = phoneDigits.isNotEmpty ? '+55$phoneDigits' : '';
    final timestamp = DateTime.now().microsecondsSinceEpoch.toString();

    final appointment = AppointmentEntity(
      id: 'manual_$timestamp',
      barberShopId: widget.barberShopId,
      barberShopName: widget.profile?.name ?? 'Barbearia',
      clientId: 'manual_client_$timestamp',
      clientName: _clientNameController.text.trim(),
      clientPhone: formattedPhone,
      servicesSummary: servicesSummary,
      totalPrice: totalPrice,
      totalDurationMinutes: totalDuration,
      scheduledDate: _selectedDate,
      scheduledTime: _formatTime(_selectedTime),
      professionalName:
          _selectedProfessionalName ?? widget.profile?.name ?? '',
      paymentMethod: _paymentMethod,
      notes: _notesController.text.trim(),
      status: BookingStatus.confirmed,
    );

    Navigator.pop(context, appointment);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final showTeamSelector =
        !(widget.profile?.isSoloBarber ?? true) && _activeTeam.isNotEmpty;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, 16, 24, 16 + bottomInset),
          child: Form(
            key: _formKey,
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
                        'Novo Agendamento Manual',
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
                  CustomTextField(
                    label: 'Nome do Cliente',
                    hintText: 'Ex: João Silva',
                    controller: _clientNameController,
                    prefixIcon: const Icon(
                      Icons.person_outline,
                      color: AppColors.primaryOrange,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 2) {
                        return 'Informe o nome do cliente';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: 'WhatsApp / Telefone (opcional)',
                    hintText: '(11) 99999-9999',
                    controller: _clientPhoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [_phoneFormatter],
                    prefixIcon: const Icon(
                      Icons.phone_outlined,
                      color: AppColors.primaryOrange,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _buildServiceSection(palette),
                  if (showTeamSelector) ...[
                    const SizedBox(height: 18),
                    Text(
                      'Profissional',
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
                      children: _activeTeam.map((member) {
                        final selected =
                            _selectedProfessionalName == member.name;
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
                          onSelected: (_) {
                            setState(
                              () => _selectedProfessionalName = member.name,
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(
                    'Data e Horário',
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
                  const SizedBox(height: 12),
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
                            'Horário',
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
                  const SizedBox(height: 18),
                  Text(
                    'Forma de pagamento',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('No local')),
                          selected: _paymentMethod == 'person',
                          selectedColor: AppColors.primaryOrange,
                          backgroundColor: palette.surfaceElevated,
                          labelStyle: TextStyle(
                            color: _paymentMethod == 'person'
                                ? AppColors.white
                                : palette.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setState(() => _paymentMethod = 'person'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('Pix / App')),
                          selected: _paymentMethod == 'app',
                          selectedColor: AppColors.primaryOrange,
                          backgroundColor: palette.surfaceElevated,
                          labelStyle: TextStyle(
                            color: _paymentMethod == 'app'
                                ? AppColors.white
                                : palette.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setState(() => _paymentMethod = 'app'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: 'Observações (opcional)',
                    hintText: 'Ex: Encaixe WhatsApp, degradê navalhado...',
                    controller: _notesController,
                  ),
                  if (_currentConflict != null || _currentTimeBlock != null) ...[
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
                              _currentConflict != null
                                  ? 'Conflito de horário com ${_currentConflict!.clientName} (${_currentConflict!.scheduledTime} • ${_currentConflict!.formattedDuration}).'
                                  : 'Horário bloqueado (${_currentTimeBlock!.formattedPeriod}${_currentTimeBlock!.reason.isNotEmpty ? ' • ${_currentTimeBlock!.reason}' : ''}).',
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
                    text: 'Criar Agendamento',
                    onPressed:
                        (_currentConflict != null || _currentTimeBlock != null)
                        ? null
                        : _onSubmit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServiceSection(AppPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Serviços',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: palette.textPrimary,
              ),
            ),
            if (_activeServices.isNotEmpty)
              TextButton(
                onPressed: () {
                  setState(() => _useCustomService = !_useCustomService);
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 32),
                ),
                child: Text(
                  _useCustomService ? 'Escolher do catálogo' : 'Serviço avulso',
                  style: TextStyle(
                    color: palette.brandOrange,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (!_useCustomService && _activeServices.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _activeServices.map((service) {
              final selected = _selectedServiceIds.contains(service.id);
              return FilterChip(
                label: Text('${service.name} (${service.formattedPrice})'),
                selected: selected,
                selectedColor: AppColors.primaryOrange,
                backgroundColor: palette.surfaceElevated,
                checkmarkColor: AppColors.white,
                labelStyle: TextStyle(
                  color: selected ? AppColors.white : palette.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                onSelected: (value) {
                  setState(() {
                    if (value) {
                      _selectedServiceIds.add(service.id);
                    } else {
                      _selectedServiceIds.remove(service.id);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ] else ...[
          CustomTextField(
            label: 'Descrição do serviço',
            hintText: 'Ex: Corte + Barba',
            controller: _customServiceController,
            validator: (value) {
              if (!_useCustomService) return null;
              if (value == null || value.trim().isEmpty) {
                return 'Informe o serviço';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'Valor (R\$)',
                  hintText: '40,00',
                  controller: _customPriceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    if (!_useCustomService) return null;
                    final parsed = double.tryParse(
                      (value ?? '').trim().replaceAll(',', '.'),
                    );
                    if (parsed == null || parsed < 0) {
                      return 'Valor inválido';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomTextField(
                  label: 'Duração (min)',
                  hintText: '30',
                  controller: _customDurationController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (!_useCustomService) return null;
                    final parsed = int.tryParse((value ?? '').trim());
                    if (parsed == null || parsed <= 0) {
                      return 'Minutos inválidos';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
