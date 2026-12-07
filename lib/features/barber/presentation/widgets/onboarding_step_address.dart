import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

class OnboardingStepAddress extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController phoneController;
  final TextEditingController cepController;
  final TextEditingController addressController;
  final TextEditingController neighborhoodController;
  final TextEditingController cityController;
  final TextEditingController imageUrlController;
  final MaskTextInputFormatter phoneFormatter;
  final MaskTextInputFormatter cepFormatter;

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
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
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
            controller: phoneController,
            keyboardType: TextInputType.phone,
            inputFormatters: [phoneFormatter],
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
            controller: cepController,
            keyboardType: TextInputType.number,
            inputFormatters: [cepFormatter],
            prefixIcon: const Icon(
              Icons.pin_drop_outlined,
              color: AppColors.primaryOrange,
              size: 22,
            ),
          ),
          const SizedBox(height: 18),
          CustomTextField(
            label: 'Endereço (Rua e número)',
            hintText: 'Ex: Rua das Flores, 123',
            controller: addressController,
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
            controller: neighborhoodController,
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
            controller: cityController,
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
          CustomTextField(
            label: 'URL da foto de capa (opcional)',
            hintText: 'https://...',
            controller: imageUrlController,
            keyboardType: TextInputType.url,
            prefixIcon: const Icon(
              Icons.image_outlined,
              color: AppColors.primaryOrange,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}
