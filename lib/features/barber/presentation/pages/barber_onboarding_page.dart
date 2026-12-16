import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/auth/domain/entities/user_entity.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_service_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:barber_flow/features/barber/presentation/widgets/onboarding_step_address.dart';
import 'package:barber_flow/features/barber/presentation/widgets/onboarding_step_business.dart';
import 'package:barber_flow/features/barber/presentation/widgets/onboarding_step_hours.dart';
import 'package:barber_flow/features/barber/presentation/widgets/onboarding_step_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class BarberOnboardingPage extends StatefulWidget {
  final UserEntity user;

  const BarberOnboardingPage({super.key, required this.user});

  @override
  State<BarberOnboardingPage> createState() => _BarberOnboardingPageState();
}

class _BarberOnboardingPageState extends State<BarberOnboardingPage> {
  int _currentStep = 0;

  final _businessFormKey = GlobalKey<FormState>();
  final _addressFormKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _aboutController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cepController = TextEditingController();
  final _addressController = TextEditingController();
  final _neighborhoodController = TextEditingController();
  final _cityController = TextEditingController();
  final _imageUrlController = TextEditingController();

  final _phoneFormatter = MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {'#': RegExp(r'[0-9]')},
  );
  final _cepFormatter = MaskTextInputFormatter(
    mask: '#####-###',
    filter: {'#': RegExp(r'[0-9]')},
  );

  bool _isSoloBarber = true;
  double? _latitude;
  double? _longitude;
  final Set<String> _selectedCategories = {'Corte', 'Barba'};
  Map<String, DayWorkingHours> _workingHours = DayWorkingHours.defaultSchedule();
  List<ShopServiceEntity> _services = [];

  @override
  void initState() {
    super.initState();
    final initialPhone = widget.user.phoneNumber ?? '';
    if (initialPhone.isNotEmpty) {
      final digits = initialPhone.replaceAll(RegExp(r'\D'), '');
      final localDigits =
          digits.startsWith('55') && digits.length >= 12 ? digits.substring(2) : digits;
      _phoneController.text = _phoneFormatter.maskText(localDigits);
    }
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

  void _showError(String message) {
    AppToast.error(context, message);
  }

  void _onNextPressed() {
    if (_currentStep == 0) {
      if (!(_businessFormKey.currentState?.validate() ?? false)) return;
      if (_selectedCategories.isEmpty) {
        _showError('Selecione pelo menos uma especialidade.');
        return;
      }
      setState(() => _currentStep = 1);
      return;
    }

    if (_currentStep == 1) {
      if (!(_addressFormKey.currentState?.validate() ?? false)) return;
      setState(() => _currentStep = 2);
      return;
    }

    if (_currentStep == 2) {
      final hasAnyOpenDay = _workingHours.values.any((d) => d.isOpen);
      if (!hasAnyOpenDay) {
        _showError('Selecione pelo menos um dia de funcionamento.');
        return;
      }

      final hasInvalidRange =
          _workingHours.values.any((d) => !d.isValidTimeRange);
      if (hasInvalidRange) {
        _showError('Corrija os horários inválidos antes de avançar.');
        return;
      }

      setState(() => _currentStep = 3);
      return;
    }

    _submitOnboarding();
  }

  void _submitOnboarding() {
    final hasAnyActiveService = _services.any((s) => s.isActive);
    if (!hasAnyActiveService) {
      _showError(
        'Adicione pelo menos 1 serviço ativo para finalizar o cadastro.',
      );
      return;
    }

    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    final formattedPhone = digits.isNotEmpty ? '+55$digits' : '';

    final profile = BarberProfileEntity(
      id: widget.user.uid,
      ownerId: widget.user.uid,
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
      isOpen: true,
      onboardingCompleted: true,
      categories: _selectedCategories.toList(),
      workingHours: _workingHours,
      services: List<ShopServiceEntity>.from(_services),
    );

    context.read<BarberShopBloc>().add(
      SaveBarberShopEvent(
        profile,
        successMessage: 'Barbearia cadastrada com sucesso!',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BarberShopBloc, BarberShopState>(
      listener: (context, state) {
        if (state is BarberShopNeedsOnboarding && state.actionError != null) {
          _showError(state.actionError!);
        }
      },
      builder: (context, state) {
        final palette = context.palette;
        final isSaving = state is BarberShopNeedsOnboarding && state.isSaving;
        final isDesktopWeb = ResponsiveLayout.isDesktopWeb(context);

        if (isDesktopWeb) {
          return Scaffold(
            backgroundColor: palette.scaffold,
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 28,
                  ),
                  child: WebContentContainer(
                    maxWidth: 780,
                    child: Container(
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: palette.border),
                      boxShadow: [
                        BoxShadow(
                          color: palette.cardShadow,
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(28, 20, 20, 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Configurar Barbearia • Passo ${_currentStep + 1} de 4',
                                  style: TextStyle(
                                    color: palette.textPrimary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: isSaving
                                    ? null
                                    : () => context.read<AuthBloc>().add(
                                        const SignOutEvent(),
                                      ),
                                child: Text(
                                  'Sair',
                                  style: TextStyle(
                                    color: palette.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: (_currentStep + 1) / 4,
                              minHeight: 6,
                              backgroundColor: palette.surfaceElevated,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.primaryOrange,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                            child: _buildCurrentStep(),
                          ),
                        ),
                        _buildBottomBar(palette, isSaving),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        }

        return Scaffold(
          backgroundColor: palette.scaffold,
          appBar: AppBar(
            backgroundColor: palette.scaffold,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: Text(
              'Passo ${_currentStep + 1} de 4',
              style: TextStyle(
                color: palette.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving
                    ? null
                    : () => context.read<AuthBloc>().add(const SignOutEvent()),
                child: Text(
                  'Sair',
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (_currentStep + 1) / 4,
                      minHeight: 6,
                      backgroundColor: palette.surfaceElevated,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primaryOrange,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: _buildCurrentStep(),
                  ),
                ),
                _buildBottomBar(palette, isSaving),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return OnboardingStepBusiness(
          formKey: _businessFormKey,
          nameController: _nameController,
          subtitleController: _subtitleController,
          aboutController: _aboutController,
          isSoloBarber: _isSoloBarber,
          onSoloChanged: (val) => setState(() => _isSoloBarber = val),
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
        );
      case 1:
        return OnboardingStepAddress(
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
        );
      case 2:
        return OnboardingStepHours(
          schedule: _workingHours,
          onChanged: (updated) => setState(() => _workingHours = updated),
        );
      default:
        return OnboardingStepServices(
          services: _services,
          onChanged: (updated) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            setState(() => _services = updated);
          },
        );
    }
  }

  Widget _buildBottomBar(AppPalette palette, bool isSaving) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: Row(
        children: [
          if (_currentStep > 0) ...[
            SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: isSaving
                    ? null
                    : () => setState(() => _currentStep -= 1),
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.brandPurple,
                  side: BorderSide(color: palette.brandPurple),
                  minimumSize: const Size(0, 52),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Voltar',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: CustomButton(
              text: isSaving
                  ? 'Salvando...'
                  : _currentStep == 3
                  ? 'Finalizar Cadastro'
                  : 'Avançar',
              onPressed: isSaving ? null : _onNextPressed,
            ),
          ),
        ],
      ),
    );
  }
}
