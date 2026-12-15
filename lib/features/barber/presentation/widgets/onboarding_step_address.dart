import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/core/presentation/widgets/image_upload_field.dart';
import 'package:barber_flow/core/services/location_service.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

typedef CepLookupFn = Future<CepAddress?> Function(String digits);
typedef AddressGeocodeFn = Future<({double latitude, double longitude})?>
    Function(String address);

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
  final CepLookupFn? cepLookup;
  final AddressGeocodeFn? addressGeocoder;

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
    this.cepLookup,
    this.addressGeocoder,
  });

  @override
  State<OnboardingStepAddress> createState() => _OnboardingStepAddressState();
}

class _OnboardingStepAddressState extends State<OnboardingStepAddress> {
  bool _isFetchingCep = false;
  String _lastLookedUpCep = '';

  @override
  void initState() {
    super.initState();
    final initialDigits = _extractDigits(widget.cepController.text);
    if (initialDigits.length == 8) {
      _lastLookedUpCep = initialDigits;
    }
    widget.cepController.addListener(_onCepChanged);
  }

  @override
  void didUpdateWidget(covariant OnboardingStepAddress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cepController != widget.cepController) {
      oldWidget.cepController.removeListener(_onCepChanged);
      widget.cepController.addListener(_onCepChanged);
    }
  }

  @override
  void dispose() {
    widget.cepController.removeListener(_onCepChanged);
    super.dispose();
  }

  String _extractDigits(String text) => text.replaceAll(RegExp(r'\D'), '');

  void _onCepChanged() {
    final digits = _extractDigits(widget.cepController.text);
    if (digits.length < 8) {
      _lastLookedUpCep = '';
      return;
    }
    if (digits.length == 8 && digits != _lastLookedUpCep) {
      _lastLookedUpCep = digits;
      _lookupCep(digits);
    }
  }

  Future<void> _lookupCep(String digits) async {
    setState(() => _isFetchingCep = true);
    final lookup = widget.cepLookup ?? LocationService.fetchAddressByCep;
    final result = await lookup(digits);
    if (!mounted) return;

    // Ignore stale response if user changed the CEP while fetching.
    if (_extractDigits(widget.cepController.text) != digits) {
      setState(() => _isFetchingCep = false);
      return;
    }

    setState(() => _isFetchingCep = false);

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'CEP não encontrado. Preencha o endereço manualmente.',
          ),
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
    final geocoder =
        widget.addressGeocoder ?? LocationService.instance.geocodeAddress;
    final coords = await geocoder(fullAddress);
    if (coords != null && mounted) {
      widget.onCoordinatesChanged?.call(coords.latitude, coords.longitude);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Endereço e contato',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Informe onde sua barbearia fica e o WhatsApp para os clientes falarem com você.',
            style: TextStyle(fontSize: 14, color: palette.textSecondary),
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
          CustomTextField(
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
            suffixIcon: _isFetchingCep
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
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
          const SizedBox(height: 18),
          ImageUploadField(
            label: 'Foto de capa da barbearia (opcional)',
            helperText:
                'Use uma foto em paisagem (deitada/horizontal) para não ficar cortada.',
            folder: 'cover',
            controller: widget.imageUrlController,
          ),
        ],
      ),
    );
  }
}
