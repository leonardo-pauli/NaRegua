import 'package:flutter/material.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_review_tab.dart';

class BarberAboutTab extends StatelessWidget {
  final BarberShop barberShop;

  const BarberAboutTab({super.key, required this.barberShop});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(
              color: Color(0xFF4B5563),
              height: 1.5,
              fontSize: 14,
            ),
            children: [
              TextSpan(
                text: barberShop.aboutText.length > 100
                    ? '${barberShop.aboutText.substring(0, 100)}... '
                    : barberShop.aboutText,
              ),
              if (barberShop.aboutText.length > 100)
                const TextSpan(
                  text: 'Ler mais',
                  style: TextStyle(
                    color: AppColors.darkNavy,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Horário de Funcionamento',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.darkNavy,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Segunda - Sexta', style: TextStyle(color: Colors.grey[500])),
            Text(
              barberShop.weekdayHours,
              style: const TextStyle(
                color: AppColors.darkNavy,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Sábado - Domingo', style: TextStyle(color: Colors.grey[500])),
            Text(
              barberShop.weekendHours,
              style: const TextStyle(
                color: AppColors.darkNavy,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        if (barberShop.isSoloBarber) ...[
          const Text(
            'Atendimento Exclusivo',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.darkNavy,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryOrange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primaryOrange.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrange.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    color: AppColors.primaryOrange,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Barbeiro Solo',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkNavy,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Este estabelecimento é operado por um único profissional dedicado.',
                        style: TextStyle(
                          color: Color(0xFF4B5563),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          const Text(
            'Nossa Equipe',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.darkNavy,
            ),
          ),
          const SizedBox(height: 16),
          ...barberShop.team.map(
            (member) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildTeamMember(
                member.name,
                member.role,
                member.rating,
                member.imageUrl,
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Divider(color: Colors.grey[200], height: 1),
        const SizedBox(height: 24),
        BarberReviewTab(barberShop: barberShop),
      ],
    );
  }

  Widget _buildTeamMember(
    String name,
    String role,
    double rating,
    String imageUrl,
  ) {
    final imageProvider = AppImageHelper.imageProvider(imageUrl);
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.scaffoldBg,
          backgroundImage: imageProvider,
          onBackgroundImageError: imageProvider != null ? (_, _) {} : null,
          child: imageProvider == null
              ? const Icon(Icons.person, color: AppColors.textLightGray)
              : null,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.darkNavy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                role,
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
            ],
          ),
        ),
        Row(
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 16),
            const SizedBox(width: 4),
            Text(
              rating.toStringAsFixed(1),
              style: TextStyle(color: Colors.grey[500], fontSize: 14),
            ),
          ],
        ),
      ],
    );
  }
}
