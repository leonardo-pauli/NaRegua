import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/core/presentation/widgets/image_upload_field.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_service_entity.dart';
import 'package:flutter/material.dart';

class ServiceFormSheet extends StatefulWidget {
  final ShopServiceEntity? initialService;

  const ServiceFormSheet({super.key, this.initialService});

  @override
  State<ServiceFormSheet> createState() => _ServiceFormSheetState();
}

class _ServiceFormSheetState extends State<ServiceFormSheet> {
  static const List<int> _quickDurations = [15, 30, 45, 60, 90];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _imageUrlController;
  late int _durationMinutes;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final s = widget.initialService;
    _nameController = TextEditingController(text: s?.name ?? '');
    _descriptionController = TextEditingController(text: s?.description ?? '');
    _priceController = TextEditingController(
      text: s != null ? s.price.toStringAsFixed(2).replaceAll('.', ',') : '',
    );
    _imageUrlController = TextEditingController(text: s?.imageUrl ?? '');
    _durationMinutes = s?.durationMinutes ?? 30;
    _isActive = s?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  double? _parsePrice(String raw) {
    final normalized = raw.trim().replaceAll('R\$', '').replaceAll(' ', '').replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final price = _parsePrice(_priceController.text) ?? 0.0;
    final service = ShopServiceEntity(
      id: widget.initialService?.id ??
          'srv_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      price: price,
      durationMinutes: _durationMinutes,
      imageUrl: _imageUrlController.text.trim(),
      isActive: _isActive,
    );

    Navigator.pop(context, service);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isEditing = widget.initialService != null;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Form(
            key: _formKey,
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
                Text(
                  isEditing ? 'Editar Serviço' : 'Novo Serviço',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 18),
                CustomTextField(
                  label: 'Nome do serviço',
                  hintText: 'Ex: Corte Degradê',
                  controller: _nameController,
                  prefixIcon: const Icon(
                    Icons.content_cut_rounded,
                    color: AppColors.primaryOrange,
                    size: 20,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 2) {
                      return 'Informe o nome do serviço';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Preço (R\$)',
                  hintText: '45,00',
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  prefixIcon: const Icon(
                    Icons.attach_money_rounded,
                    color: AppColors.primaryOrange,
                    size: 20,
                  ),
                  validator: (value) {
                    final parsed = _parsePrice(value ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Informe um valor válido maior que zero';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Duração estimada',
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
                  children: _quickDurations.map((minutes) {
                    final selected = _durationMinutes == minutes;
                    return ChoiceChip(
                      label: Text('$minutes min'),
                      selected: selected,
                      selectedColor: AppColors.primaryOrange,
                      labelStyle: TextStyle(
                        color: selected ? AppColors.white : palette.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      backgroundColor: palette.surfaceElevated,
                      onSelected: (_) =>
                          setState(() => _durationMinutes = minutes),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Descrição (opcional)',
                  hintText: 'Ex: Inclui lavagem e finalização',
                  controller: _descriptionController,
                ),
                const SizedBox(height: 14),
                ImageUploadField(
                  label: 'Foto do serviço (opcional)',
                  folder: 'services',
                  controller: _imageUrlController,
                  isCircular: true,
                  enableSquareCrop: true,
                  cropTitle: 'Enquadrar foto do serviço',
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Serviço ativo para agendamento',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: palette.textPrimary,
                    ),
                  ),
                  value: _isActive,
                  activeThumbColor: AppColors.white,
                  activeTrackColor: AppColors.primaryOrange,
                  onChanged: (val) => setState(() => _isActive = val),
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: isEditing ? 'Salvar Serviço' : 'Adicionar Serviço',
                  onPressed: _onSubmit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
