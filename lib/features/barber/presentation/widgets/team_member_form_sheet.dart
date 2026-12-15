import 'package:barber_flow/core/presentation/widgets/custom_button.dart';
import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/core/presentation/widgets/image_upload_field.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_team_member_entity.dart';
import 'package:flutter/material.dart';

class TeamMemberFormSheet extends StatefulWidget {
  final ShopTeamMemberEntity? initialMember;

  const TeamMemberFormSheet({super.key, this.initialMember});

  @override
  State<TeamMemberFormSheet> createState() => _TeamMemberFormSheetState();
}

class _TeamMemberFormSheetState extends State<TeamMemberFormSheet> {
  static const List<double> _commissionPresets = [30, 40, 50, 60, 70];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _roleController;
  late final TextEditingController _commissionController;
  late final TextEditingController _imageUrlController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final m = widget.initialMember;
    _nameController = TextEditingController(text: m?.name ?? '');
    _roleController = TextEditingController(text: m?.role ?? 'Barbeiro');
    final initialCommission = m?.commissionPercent ?? 50.0;
    _commissionController = TextEditingController(
      text: initialCommission == initialCommission.roundToDouble()
          ? initialCommission.toStringAsFixed(0)
          : initialCommission.toStringAsFixed(1),
    );
    _imageUrlController = TextEditingController(text: m?.imageUrl ?? '');
    _isActive = m?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _commissionController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  double? _parseCommission(String raw) {
    final normalized = raw.trim().replaceAll('%', '').replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final commission = (_parseCommission(_commissionController.text) ?? 50.0)
        .clamp(0.0, 100.0);

    final member = ShopTeamMemberEntity(
      id: widget.initialMember?.id ??
          'tm_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      role: _roleController.text.trim(),
      rating: widget.initialMember?.rating ?? 5.0,
      imageUrl: _imageUrlController.text.trim(),
      isActive: _isActive,
      commissionPercent: commission,
    );

    Navigator.pop(context, member);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isEditing = widget.initialMember != null;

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
                  isEditing ? 'Editar Profissional' : 'Novo Profissional',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 18),
                CustomTextField(
                  label: 'Nome do profissional',
                  hintText: 'Ex: Lucas Rocha',
                  controller: _nameController,
                  prefixIcon: const Icon(
                    Icons.person_outline,
                    color: AppColors.primaryOrange,
                    size: 20,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 2) {
                      return 'Informe o nome do profissional';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Cargo / Especialidade',
                  hintText: 'Ex: Barbeiro Sênior, Degradê e Barba',
                  controller: _roleController,
                  prefixIcon: const Icon(
                    Icons.badge_outlined,
                    color: AppColors.primaryOrange,
                    size: 20,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe o cargo ou especialidade';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                CustomTextField(
                  label: 'Comissão do profissional (%)',
                  hintText: 'Ex: 50',
                  controller: _commissionController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  prefixIcon: const Icon(
                    Icons.percent_rounded,
                    color: AppColors.primaryOrange,
                    size: 20,
                  ),
                  validator: (value) {
                    final parsed = _parseCommission(value ?? '');
                    if (parsed == null || parsed < 0 || parsed > 100) {
                      return 'Informe um percentual entre 0 e 100';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _commissionPresets.map((pct) {
                    final current = _parseCommission(_commissionController.text);
                    final selected = current == pct;
                    return ChoiceChip(
                      label: Text('${pct.toStringAsFixed(0)}%'),
                      selected: selected,
                      selectedColor: AppColors.primaryOrange,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected ? AppColors.white : palette.textPrimary,
                      ),
                      backgroundColor: palette.surfaceElevated,
                      onSelected: (_) {
                        setState(() {
                          _commissionController.text = pct.toStringAsFixed(0);
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                ImageUploadField(
                  label: 'Foto do profissional (opcional)',
                  folder: 'team',
                  controller: _imageUrlController,
                  isCircular: true,
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Disponível para agendamentos',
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
                  text: isEditing
                      ? 'Salvar Profissional'
                      : 'Adicionar Profissional',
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
