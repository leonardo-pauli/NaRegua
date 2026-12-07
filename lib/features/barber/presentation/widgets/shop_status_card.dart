import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class ShopStatusCard extends StatelessWidget {
  final bool isOpen;
  final bool isLoading;
  final ValueChanged<bool> onToggle;

  const ShopStatusCard({
    super.key,
    required this.isOpen,
    required this.isLoading,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = isOpen ? Colors.green.shade600 : Colors.red.shade600;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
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
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkNavy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isOpen
                      ? 'Visível para novos agendamentos'
                      : 'Pausada temporariamente para clientes',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textGray,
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
              activeTrackColor: Colors.green.shade600,
              onChanged: onToggle,
            ),
        ],
      ),
    );
  }
}
