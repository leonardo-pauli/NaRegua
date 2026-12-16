import 'package:barber_flow/core/platform/platform_capabilities.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/services/image_upload_service.dart';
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
import 'package:image_picker/image_picker.dart';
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

  static const int _maxPortfolioPhotos = 6;

  late bool _isSoloBarber;
  double? _latitude;
  double? _longitude;
  late Set<String> _selectedCategories;
  late Map<String, DayWorkingHours> _workingHours;
  late int _cancellationPolicyHours;
  late bool _requireConfirmation;
  late List<String> _portfolioImages;
  bool _isAddingPortfolioPhoto = false;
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
    _portfolioImages = List<String>.from(p.portfolioImages);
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
    if (isError) {
      AppToast.error(context, message);
    } else {
      AppToast.success(context, message);
    }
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
      portfolioImages: _portfolioImages,
    );

    _submitted = true;
    context.read<BarberShopBloc>().add(
      SaveBarberShopEvent(
        updated,
        successMessage: 'Dados da barbearia atualizados!',
      ),
    );
  }

  Future<void> _addPortfolioPhoto() async {
    if (_isAddingPortfolioPhoto ||
        _portfolioImages.length >= _maxPortfolioPhotos) {
      return;
    }

    final ImageSource? source;
    if (!PlatformCapabilities.supportsCameraCapture) {
      source = ImageSource.gallery;
    } else {
      final palette = context.palette;
      source = await showModalBottomSheet<ImageSource>(
        context: context,
        backgroundColor: palette.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (sheetContext) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Adicionar foto ao portfólio',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.primaryOrange,
                  ),
                  title: Text(
                    'Escolher da galeria',
                    style: TextStyle(color: palette.textPrimary),
                  ),
                  onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.primaryOrange,
                  ),
                  title: Text(
                    'Tirar foto com a câmera',
                    style: TextStyle(color: palette.textPrimary),
                  ),
                  onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (source == null || !mounted) return;
    setState(() => _isAddingPortfolioPhoto = true);
    try {
      final encoded = await ImageUploadService().pickCropAndEncode(
        context,
        source: source,
        title: 'Enquadrar foto do portfólio',
        showCircleGuide: false,
        outputSize: 320,
      );
      if (!mounted) return;
      if (encoded != null && encoded.trim().isNotEmpty) {
        setState(() => _portfolioImages.add(encoded.trim()));
      }
    } on ImageUploadException catch (e) {
      _showSnackBar(e.message);
    } catch (_) {
      _showSnackBar('Não foi possível adicionar a foto ao portfólio.');
    } finally {
      if (mounted) {
        setState(() => _isAddingPortfolioPhoto = false);
      }
    }
  }

  Widget _buildPortfolioSection(AppPalette palette) {
    final canAddMore = _portfolioImages.length < _maxPortfolioPhotos;
    final totalItems = _portfolioImages.length + (canAddMore ? 1 : 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Portfólio de cortes',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: palette.textPrimary,
              ),
            ),
            Text(
              '${_portfolioImages.length}/$_maxPortfolioPhotos',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Mostre seus melhores cortes e trabalhos na aba Sobre da barbearia.',
          style: TextStyle(fontSize: 13, color: palette.textSecondary),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalItems,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            if (index == _portfolioImages.length) {
              return InkWell(
                onTap: _isAddingPortfolioPhoto ? null : _addPortfolioPhoto,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  decoration: BoxDecoration(
                    color: palette.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: palette.brandOrange.withValues(alpha: 0.45),
                    ),
                  ),
                  child: _isAddingPortfolioPhoto
                      ? const Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primaryOrange,
                            ),
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo_outlined,
                              color: palette.brandOrange,
                              size: 24,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Adicionar',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: palette.brandOrange,
                              ),
                            ),
                          ],
                        ),
                ),
              );
            }

            final url = _portfolioImages[index];
            return Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: AppNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => Container(
                      color: palette.surfaceElevated,
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: palette.textMuted,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: GestureDetector(
                    onTap: () =>
                        setState(() => _portfolioImages.removeAt(index)),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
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
        final isDesktop = ResponsiveLayout.isDesktopWeb(context);

        Widget buildBusinessAndAddress() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OnboardingStepBusiness(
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
          ],
        );

        Widget buildPortfolioHoursAndPolicies() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPortfolioSection(palette),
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
              onChanged: (updated) => setState(() => _workingHours = updated),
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
              child: Material(
                type: MaterialType.transparency,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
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
              'Defina a antecedência mínima para o cliente cancelar ou remarcar pelo aplicativo.',
              style: TextStyle(fontSize: 13, color: palette.textSecondary),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: const [0, 1, 2, 4, 12, 24].map((hours) {
                final selected = _cancellationPolicyHours == hours;
                final label = hours == 0 ? 'Sem restrição' : '${hours}h antes';
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  selectedColor: AppColors.primaryOrange,
                  labelStyle: TextStyle(
                    color: selected ? AppColors.white : palette.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  backgroundColor: palette.surfaceElevated,
                  onSelected: (_) =>
                      setState(() => _cancellationPolicyHours = hours),
                );
              }).toList(),
            ),
          ],
        );

        return Scaffold(
          backgroundColor: palette.scaffold,
          appBar: AppBar(
            backgroundColor: AppColors.darkNavy,
            foregroundColor: AppColors.white,
            title: const Text(
              'Editar Barbearia',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              if (isDesktop)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: ElevatedButton.icon(
                      onPressed: isSaving ? null : _onSavePressed,
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: Text(
                        isSaving ? 'Salvando...' : 'Salvar Alterações',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryOrange,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: isDesktop
                ? SingleChildScrollView(
                    child: WebContentContainer(
                      maxWidth: 1180,
                      desktopPadding: const EdgeInsets.all(28),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: palette.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: palette.border),
                              ),
                              child: buildBusinessAndAddress(),
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: palette.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: palette.border),
                              ),
                              child: buildPortfolioHoursAndPolicies(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildBusinessAndAddress(),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 28),
                                child: Divider(),
                              ),
                              buildPortfolioHoursAndPolicies(),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          border: Border(
                            top: BorderSide(color: palette.border),
                          ),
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
