import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/core/presentation/widgets/image_upload_field.dart';
import 'package:barber_flow/core/services/location_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class OnboardingStepAddress extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController phoneController;
  final TextEditingController cepController;
  final TextEditingController addressController;
  final TextEditingController neighborhoodController;
  final TextEditingController cityController;
  final TextEditingController imageUrlController;
  final MaskTextInputFormatter phoneFormatter;
  final MaskTextInputFormatter cepFormatter;
  final double? latitude;
  final double? longitude;
  final void Function(double lat, double lng)? onCoordinatesChanged;

  const OnboardingStepAddress({
    super.key,
    required this.formKey,
    required this.phoneController,
    required this.cepController,
    required this.addressController,
    required this.neighborhoodController,
    required this.cityController,
    required this.imageUrlController,
    required this.phoneFormatter,
    required this.cepFormatter,
    this.latitude,
    this.longitude,
    this.onCoordinatesChanged,
  });

  @override
  State<OnboardingStepAddress> createState() => _OnboardingStepAddressState();
}

class _OnboardingStepAddressState extends State<OnboardingStepAddress> {
  bool _isFetchingCep = false;
  bool _isFetchingGps = false;

  Future<void> _lookupCep() async {
    final digits = widget.cepController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite um CEP completo com 8 dígitos.')),
      );
      return;
    }

    setState(() => _isFetchingCep = true);
    final result = await LocationService.fetchAddressByCep(digits);
    if (!mounted) return;
    setState(() => _isFetchingCep = false);

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('CEP não encontrado. Preencha o endereço manualmente.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    if (result.street.isNotEmpty) {
      widget.addressController.text = result.street;
    }
    if (result.neighborhood.isNotEmpty) {
      widget.neighborhoodController.text = result.neighborhood;
    }
    if (result.cityWithUf.isNotEmpty) {
      widget.cityController.text = result.cityWithUf;
    }

    final fullAddress = [
      result.street,
      result.neighborhood,
      result.cityWithUf,
      'Brasil',
    ].where((p) => p.isNotEmpty).join(', ');
    final coords = await LocationService.instance.geocodeAddress(fullAddress);
    if (coords != null && mounted) {
      widget.onCoordinatesChanged?.call(coords.latitude, coords.longitude);
    }
  }

  Future<void> _useCurrentGps() async {
    setState(() => _isFetchingGps = true);
    final loc = await LocationService.instance.requestAndFetchCurrentLocation();
    if (!mounted) return;
    setState(() => _isFetchingGps = false);

    if (loc == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Não foi possível obter o GPS. Verifique as permissões de localização.',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    widget.onCoordinatesChanged?.call(loc.latitude, loc.longitude);
    if (widget.cityController.text.trim().isEmpty &&
        loc.cityLabel.trim().isNotEmpty) {
      widget.cityController.text = loc.cityLabel;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Localização GPS capturada com sucesso!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasCoords = widget.latitude != null && widget.longitude != null;

    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Endereço e contato',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.darkNavy,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Informe onde sua barbearia fica e o WhatsApp para os clientes falarem com você.',
            style: TextStyle(fontSize: 14, color: AppColors.textGray),
          ),
          const SizedBox(height: 24),
          CustomTextField(
            label: 'WhatsApp / Telefone comercial',
            hintText: '(11) 99999-9999',
            controller: widget.phoneController,
            keyboardType: TextInputType.phone,
            inputFormatters: [widget.phoneFormatter],
            prefixIcon: const Icon(
              Icons.phone_outlined,
              color: AppColors.primaryOrange,
              size: 22,
            ),
            validator: (value) {
              final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
              if (digits.length < 10) {
                return 'Informe um telefone válido com DDD';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'CEP (opcional)',
                  hintText: '00000-000',
                  controller: widget.cepController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [widget.cepFormatter],
                  prefixIcon: const Icon(
                    Icons.pin_drop_outlined,
                    color: AppColors.primaryOrange,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 54,
                child: OutlinedButton(
                  onPressed: _isFetchingCep ? null : _lookupCep,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.darkNavy,
                    side: const BorderSide(color: AppColors.darkNavy),
                    minimumSize: const Size(0, 54),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isFetchingCep
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Buscar CEP',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          CustomTextField(
            label: 'Endereço (Rua e número)',
            hintText: 'Ex: Rua das Flores, 123',
            controller: widget.addressController,
            prefixIcon: const Icon(
              Icons.location_on_outlined,
              color: AppColors.primaryOrange,
              size: 22,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Informe o endereço da barbearia';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          CustomTextField(
            label: 'Bairro',
            hintText: 'Ex: Centro',
            controller: widget.neighborhoodController,
            prefixIcon: const Icon(
              Icons.map_outlined,
              color: AppColors.primaryOrange,
              size: 22,
            ),
          ),
          const SizedBox(height: 18),
          CustomTextField(
            label: 'Cidade / UF',
            hintText: 'Ex: São Paulo - SP',
            controller: widget.cityController,
            prefixIcon: const Icon(
              Icons.location_city_outlined,
              color: AppColors.primaryOrange,
              size: 22,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Informe a cidade';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _isFetchingGps ? null : _useCurrentGps,
              icon: _isFetchingGps
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      hasCoords
                          ? Icons.check_circle_outline
                          : Icons.my_location_rounded,
                      size: 18,
                      color: hasCoords
                          ? Colors.green.shade700
                          : AppColors.darkNavy,
                    ),
              label: Text(
                hasCoords
                    ? 'Localização GPS salva (atualizar)'
                    : 'Usar minha localização atual (GPS)',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: hasCoords
                      ? Colors.green.shade700
                      : AppColors.darkNavy,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: hasCoords
                      ? Colors.green.shade600
                      : AppColors.darkNavy,
                ),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          ImageUploadField(
            label: 'Foto de capa (opcional)',
            folder: 'cover',
            controller: widget.imageUrlController,
          ),
        ],
      ),
    );
  }
}
