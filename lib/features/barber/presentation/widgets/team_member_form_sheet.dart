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
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _roleController;
  late final TextEditingController _imageUrlController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final m = widget.initialMember;
    _nameController = TextEditingController(text: m?.name ?? '');
    _roleController = TextEditingController(text: m?.role ?? 'Barbeiro');
    _imageUrlController = TextEditingController(text: m?.imageUrl ?? '');
    _isActive = m?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final member = ShopTeamMemberEntity(
      id: widget.initialMember?.id ??
          'tm_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      role: _roleController.text.trim(),
      rating: widget.initialMember?.rating ?? 5.0,
      imageUrl: _imageUrlController.text.trim(),
      isActive: _isActive,
    );

    Navigator.pop(context, member);
  }

  @override
  Widget build(BuildContext context) {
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
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isEditing ? 'Editar Profissional' : 'Novo Profissional',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkNavy,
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
                ImageUploadField(
                  label: 'Foto do profissional (opcional)',
                  folder: 'team',
                  controller: _imageUrlController,
                  isCircular: true,
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Disponível para agendamentos',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkNavy,
                    ),
                  ),
                  value: _isActive,
                  activeThumbColor: AppColors.white,
                  activeTrackColor: AppColors.darkNavy,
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
