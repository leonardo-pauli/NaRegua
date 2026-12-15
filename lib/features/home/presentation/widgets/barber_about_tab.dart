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
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: TextStyle(
              color: palette.textSecondary,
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
                TextSpan(
                  text: 'Ler mais',
                  style: TextStyle(
                    color: palette.brandPurple,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Horário de Funcionamento',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Segunda - Sexta', style: TextStyle(color: palette.textSecondary)),
            Text(
              barberShop.weekdayHours,
              style: TextStyle(
                color: palette.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Sábado - Domingo', style: TextStyle(color: palette.textSecondary)),
            Text(
              barberShop.weekendHours,
              style: TextStyle(
                color: palette.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        if (barberShop.isSoloBarber) ...[
          Text(
            'Atendimento Exclusivo',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.brandOrange.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: palette.brandOrange.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: palette.brandOrange.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person,
                    color: palette.brandOrange,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Barbeiro Solo',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: palette.textPrimary,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Este estabelecimento é operado por um único profissional dedicado.',
                        style: TextStyle(
                          color: palette.textSecondary,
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
          Text(
            'Nossa Equipe',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...barberShop.team.map(
            (member) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildTeamMember(
                context,
                member.name,
                member.role,
                member.rating,
                member.imageUrl,
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Divider(color: palette.divider, height: 1),
        const SizedBox(height: 24),
        BarberReviewTab(barberShop: barberShop),
      ],
    );
  }

  Widget _buildTeamMember(
    BuildContext context,
    String name,
    String role,
    double rating,
    String imageUrl,
  ) {
    final palette = context.palette;
    final imageProvider = AppImageHelper.imageProvider(imageUrl);
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: palette.surfaceElevated,
          backgroundImage: imageProvider,
          onBackgroundImageError: imageProvider != null ? (_, _) {} : null,
          child: imageProvider == null
              ? Icon(Icons.person, color: palette.textMuted)
              : null,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                role,
                style: TextStyle(color: palette.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
        Row(
          children: [
            const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
            const SizedBox(width: 4),
            Text(
              rating.toStringAsFixed(1),
              style: TextStyle(color: palette.textSecondary, fontSize: 14),
            ),
          ],
        ),
      ],
    );
  }
}
