import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class ShopStatusCard extends StatelessWidget {
  final bool isOpen;
  final bool isLoading;
  final bool isManualOverride;
  final String? statusSubtitle;
  final ValueChanged<bool> onToggle;
  final VoidCallback? onResetToAutomatic;

  const ShopStatusCard({
    super.key,
    required this.isOpen,
    required this.isLoading,
    this.isManualOverride = false,
    this.statusSubtitle,
    required this.onToggle,
    this.onResetToAutomatic,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final statusColor = isOpen ? AppColors.success : AppColors.error;
    final defaultSubtitle = isOpen
        ? 'Visível para novos agendamentos'
        : 'Fechada no momento • Ative para abrir fora do horário';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: AppRadius.chip,
                ),
                child: Icon(
                  isOpen ? Icons.storefront_rounded : Icons.lock_clock_outlined,
                  color: statusColor,
                  size: 21,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isOpen ? 'Barbearia Aberta' : 'Barbearia Fechada',
                      style: AppTheme.displayStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      statusSubtitle ?? defaultSubtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              else
                Switch(
                  value: isOpen,
                  activeThumbColor: AppColors.white,
                  activeTrackColor: AppColors.success,
                  onChanged: onToggle,
                ),
            ],
          ),
          if (isManualOverride && onResetToAutomatic != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: isLoading ? null : onResetToAutomatic,
                icon: const Icon(
                  Icons.schedule_rounded,
                  size: 15,
                  color: AppColors.primaryOrange,
                ),
                label: const Text(
                  'Voltar ao horário automático',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryOrange,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  minimumSize: const Size(0, 28),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
