import 'package:barber_flow/core/presentation/widgets/custom_text_field.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class OnboardingStepBusiness extends StatelessWidget {
  static const List<String> availableCategories = [
    'Corte',
    'Barba',
    'Degradê',
    'Sobrancelha',
    'Pigmentação',
    'Hidratação',
    'Infantil',
  ];

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController subtitleController;
  final TextEditingController aboutController;
  final bool isSoloBarber;
  final ValueChanged<bool> onSoloChanged;
  final Set<String> selectedCategories;
  final ValueChanged<String> onToggleCategory;

  const OnboardingStepBusiness({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.subtitleController,
    required this.aboutController,
    required this.isSoloBarber,
    required this.onSoloChanged,
    required this.selectedCategories,
    required this.onToggleCategory,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sobre o seu negócio',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Conte aos clientes o nome da sua barbearia e como você trabalha.',
            style: TextStyle(fontSize: 14, color: palette.textSecondary),
          ),
          const SizedBox(height: 24),
          CustomTextField(
            label: 'Nome da Barbearia ou Profissional',
            hintText: 'Ex: Barbearia Dom Bigode',
            controller: nameController,
            prefixIcon: const Icon(
              Icons.storefront_outlined,
              color: AppColors.primaryOrange,
              size: 22,
            ),
            validator: (value) {
              if (value == null || value.trim().length < 2) {
                return 'Informe o nome da barbearia (mínimo 2 caracteres)';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          CustomTextField(
            label: 'Subtítulo / Slogan (opcional)',
            hintText: 'Ex: Cortes clássicos, degradê e barboterapia',
            controller: subtitleController,
            prefixIcon: const Icon(
              Icons.auto_awesome_outlined,
              color: AppColors.primaryOrange,
              size: 22,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Modelo de operação',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _OperationModelCard(
                  title: 'Barbeiro Autônomo',
                  subtitle: 'Atendo sozinho',
                  icon: Icons.person_outline,
                  selected: isSoloBarber,
                  onTap: () => onSoloChanged(true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _OperationModelCard(
                  title: 'Com Equipe',
                  subtitle: 'Vários barbeiros',
                  icon: Icons.groups_outlined,
                  selected: !isSoloBarber,
                  onTap: () => onSoloChanged(false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Especialidades',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: availableCategories.map((category) {
              final isSelected = selectedCategories.contains(category);
              return FilterChip(
                label: Text(category),
                selected: isSelected,
                onSelected: (_) => onToggleCategory(category),
                selectedColor: AppColors.primaryOrange,
                checkmarkColor: AppColors.white,
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.white : palette.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: palette.surfaceElevated,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(
            'Sobre a barbearia (opcional)',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: aboutController,
            maxLines: 3,
            style: TextStyle(color: palette.textPrimary),
            decoration: InputDecoration(
              hintText: 'Descreva o ambiente, diferenciais ou estacionamento...',
              filled: true,
              fillColor: palette.surfaceElevated,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OperationModelCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _OperationModelCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      color: selected
          ? palette.brandPurple.withValues(alpha: 0.12)
          : palette.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? palette.brandOrange : palette.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 26,
                color: selected ? palette.brandOrange : palette.textSecondary,
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
