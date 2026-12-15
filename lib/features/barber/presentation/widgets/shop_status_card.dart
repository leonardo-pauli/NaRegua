import 'package:barber_flow/core/theme/app_colors.dart';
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
    final statusColor = isOpen ? AppColors.success : Colors.red.shade400;
    final defaultSubtitle = isOpen
        ? 'Visível para novos agendamentos'
        : 'Fechada no momento • Ative para abrir fora do horário';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: palette.cardShadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isOpen ? Icons.storefront_rounded : Icons.lock_clock_outlined,
                  color: statusColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isOpen ? 'Barbearia Aberta' : 'Barbearia Fechada',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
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
