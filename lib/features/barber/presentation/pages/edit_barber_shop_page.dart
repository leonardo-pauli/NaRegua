import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:barber_flow/features/barber/presentation/widgets/onboarding_step_address.dart';
import 'package:barber_flow/features/barber/presentation/widgets/onboarding_step_business.dart';
import 'package:barber_flow/features/barber/presentation/widgets/working_hours_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class EditBarberShopPage extends StatefulWidget {
  final BarberProfileEntity profile;

  const EditBarberShopPage({super.key, required this.profile});

  @override
  State<EditBarberShopPage> createState() => _EditBarberShopPageState();
}

class _EditBarberShopPageState extends State<EditBarberShopPage> {
  final _businessFormKey = GlobalKey<FormState>();
  final _addressFormKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _subtitleController;
  late final TextEditingController _aboutController;
  late final TextEditingController _phoneController;
  late final TextEditingController _cepController;
  late final TextEditingController _addressController;
  late final TextEditingController _neighborhoodController;
  late final TextEditingController _cityController;
  late final TextEditingController _imageUrlController;

  final _phoneFormatter = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {'#': RegExp(r'[0-9]')},
  );
  final _cepFormatter = MaskTextInputFormatter(
    mask: '#####-###',
    filter: {'#': RegExp(r'[0-9]')},
  );

  late bool _isSoloBarber;
  double? _latitude;
  double? _longitude;
  late Set<String> _selectedCategories;
  late Map<String, DayWorkingHours> _workingHours;
  late int _cancellationPolicyHours;
  late bool _requireConfirmation;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _nameController = TextEditingController(text: p.name);
    _subtitleController = TextEditingController(text: p.subtitle);
    _aboutController = TextEditingController(text: p.aboutText);
    _cepController = TextEditingController(text: p.cep);
    _addressController = TextEditingController(text: p.address);
    _neighborhoodController = TextEditingController(text: p.neighborhood);
    _cityController = TextEditingController(text: p.city);
    _imageUrlController = TextEditingController(text: p.imageUrl);

    final digits = p.phoneNumber.replaceAll(RegExp(r'\D'), '');
    final localDigits =
        digits.startsWith('55') && digits.length >= 12 ? digits.substring(2) : digits;
    _phoneController = TextEditingController(
      text: _phoneFormatter.maskText(localDigits),
    );

    _isSoloBarber = p.isSoloBarber;
    _latitude = p.latitude;
    _longitude = p.longitude;
    _selectedCategories = Set<String>.from(p.categories);
    _workingHours = Map<String, DayWorkingHours>.from(p.workingHours);
    _cancellationPolicyHours = p.cancellationPolicyHours;
    _requireConfirmation = p.requireConfirmation;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subtitleController.dispose();
    _aboutController.dispose();
    _phoneController.dispose();
    _cepController.dispose();
    _addressController.dispose();
    _neighborhoodController.dispose();
    _cityController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _onSavePressed() {
    final businessValid = _businessFormKey.currentState?.validate() ?? false;
    final addressValid = _addressFormKey.currentState?.validate() ?? false;
    if (!businessValid || !addressValid) return;

    if (_selectedCategories.isEmpty) {
      _showSnackBar('Selecione pelo menos uma especialidade.');
      return;
    }

    if (!_workingHours.values.any((d) => d.isOpen)) {
      _showSnackBar('Selecione pelo menos um dia de funcionamento.');
      return;
    }

    if (_workingHours.values.any((d) => !d.isValidTimeRange)) {
      _showSnackBar('Corrija os horários inválidos antes de salvar.');
      return;
    }

    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    final formattedPhone = digits.isNotEmpty ? '+55$digits' : '';

    final updated = widget.profile.copyWith(
      name: _nameController.text.trim(),
      subtitle: _subtitleController.text.trim(),
      aboutText: _aboutController.text.trim(),
      imageUrl: _imageUrlController.text.trim(),
      phoneNumber: formattedPhone,
      address: _addressController.text.trim(),
      neighborhood: _neighborhoodController.text.trim(),
      city: _cityController.text.trim(),
      cep: _cepController.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      isSoloBarber: _isSoloBarber,
      onboardingCompleted: true,
      categories: _selectedCategories.toList(),
      workingHours: _workingHours,
      cancellationPolicyHours: _cancellationPolicyHours,
      requireConfirmation: _requireConfirmation,
    );

    _submitted = true;
    context.read<BarberShopBloc>().add(
      SaveBarberShopEvent(
        updated,
        successMessage: 'Dados da barbearia atualizados!',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BarberShopBloc, BarberShopState>(
      listener: (context, state) {
        if (!_submitted) return;
        if (state is BarberShopLoaded && !state.isSaving) {
          if (state.actionError != null) {
            _submitted = false;
            _showSnackBar(state.actionError!);
          } else {
            _submitted = false;
            Navigator.pop(context);
          }
        }
      },
      builder: (context, state) {
        final palette = context.palette;
        final isSaving = state is BarberShopLoaded && state.isSaving;

        return Scaffold(
          backgroundColor: palette.scaffold,
          appBar: AppBar(
            backgroundColor: AppColors.darkNavy,
            foregroundColor: AppColors.white,
            title: const Text(
              'Editar Barbearia',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        OnboardingStepBusiness(
                          formKey: _businessFormKey,
                          nameController: _nameController,
                          subtitleController: _subtitleController,
                          aboutController: _aboutController,
                          isSoloBarber: _isSoloBarber,
                          onSoloChanged: (val) =>
                              setState(() => _isSoloBarber = val),
                          selectedCategories: _selectedCategories,
                          onToggleCategory: (category) {
                            setState(() {
                              if (_selectedCategories.contains(category)) {
                                _selectedCategories.remove(category);
                              } else {
                                _selectedCategories.add(category);
                              }
                            });
                          },
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Divider(),
                        ),
                        OnboardingStepAddress(
                          formKey: _addressFormKey,
                          phoneController: _phoneController,
                          cepController: _cepController,
                          addressController: _addressController,
                          neighborhoodController: _neighborhoodController,
                          cityController: _cityController,
                          imageUrlController: _imageUrlController,
                          phoneFormatter: _phoneFormatter,
                          cepFormatter: _cepFormatter,
                          latitude: _latitude,
                          longitude: _longitude,
                          onCoordinatesChanged: (lat, lng) {
                            setState(() {
                              _latitude = lat;
                              _longitude = lng;
                            });
                          },
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Divider(),
                        ),
                        Text(
                          'Horários de funcionamento',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        WorkingHoursEditor(
                          schedule: _workingHours,
                          onChanged: (updated) =>
                              setState(() => _workingHours = updated),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Divider(),
                        ),
                        Text(
                          'Confirmação de agendamentos',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: palette.border),
                          ),
                          child: SwitchListTile(
                            value: _requireConfirmation,
                            activeThumbColor: AppColors.white,
                            activeTrackColor: AppColors.primaryOrange,
                            title: Text(
                              'Exigir confirmação manual',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                _requireConfirmation
                                    ? 'Novos agendamentos entram como pendentes até você confirmar na agenda.'
                                    : 'Agendamento direto ativo: o horário já entra confirmado na hora para o cliente.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: palette.textSecondary,
                                  height: 1.35,
                                ),
                              ),
                            ),
                            onChanged: (value) {
                              setState(() => _requireConfirmation = value);
                            },
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Divider(),
                        ),
                        Text(
                          'Política de cancelamento',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Defina a antecedência mínima para o cliente cancelar pelo aplicativo.',
                          style: TextStyle(
                            fontSize: 13,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: const [0, 1, 2, 4, 12, 24].map((hours) {
                            final selected = _cancellationPolicyHours == hours;
                            final label =
                                hours == 0 ? 'Sem restrição' : '${hours}h antes';
                            return ChoiceChip(
                              label: Text(label),
                              selected: selected,
                              selectedColor: AppColors.primaryOrange,
                              labelStyle: TextStyle(
                                color: selected
                                    ? AppColors.white
                                    : palette.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              backgroundColor: palette.surfaceElevated,
                              onSelected: (_) => setState(
                                () => _cancellationPolicyHours = hours,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    border: Border(top: BorderSide(color: palette.border)),
                  ),
                  child: CustomButton(
                    text: isSaving ? 'Salvando...' : 'Salvar Alterações',
                    onPressed: isSaving ? null : _onSavePressed,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
