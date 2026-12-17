import 'package:flutter/material.dart';
import 'package:barber_flow/core/presentation/widgets/app_network_image.dart';
import 'package:barber_flow/core/presentation/widgets/na_regua_ui.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_review_tab.dart';

class BarberAboutTab extends StatefulWidget {
  final BarberShop barberShop;

  const BarberAboutTab({super.key, required this.barberShop});

  @override
  State<BarberAboutTab> createState() => _BarberAboutTabState();
}

class _BarberAboutTabState extends State<BarberAboutTab> {
  static const int _previewLength = 100;
  bool _isExpanded = false;

  BarberShop get barberShop => widget.barberShop;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final about = barberShop.aboutText.trim();
    final needsTruncation = about.length > _previewLength;
    final displayText = needsTruncation && !_isExpanded
        ? '${about.substring(0, _previewLength).trimRight()}... '
        : needsTruncation
        ? '$about '
        : about;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topLeft,
          child: Text.rich(
            TextSpan(
              style: TextStyle(
                color: palette.textSecondary,
                height: 1.5,
                fontSize: 14,
              ),
              children: [
                TextSpan(text: displayText),
                if (needsTruncation)
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: GestureDetector(
                      onTap: () => setState(() => _isExpanded = !_isExpanded),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          _isExpanded ? 'Ler menos' : 'Ler mais',
                          style: TextStyle(
                            color: palette.brandPurple,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            decoration: TextDecoration.underline,
                            decorationColor: palette.brandPurple,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Horário de Funcionamento',
          style: AppTheme.displayStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const NaReguaPrecisionRule(),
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
            style: AppTheme.displayStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: AppRadius.control,
              border: Border.all(color: palette.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: palette.brandOrange.withValues(alpha: 0.12),
                    borderRadius: AppRadius.chip,
                  ),
                  child: Icon(
                    Icons.person_rounded,
                    color: palette.brandOrange,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Barbeiro Solo',
                        style: AppTheme.displayStyle(
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                          fontSize: 15.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Este estabelecimento é operado por um único profissional dedicado.',
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 12.5,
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
            style: AppTheme.displayStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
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
        if (barberShop.portfolioImages.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            'Portfólio de Cortes',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: barberShop.portfolioImages.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final imgUrl = barberShop.portfolioImages[index];
              return GestureDetector(
                onTap: () => _openPortfolioPreview(context, imgUrl),
                child: ClipRRect(
                  borderRadius: AppRadius.chip,
                  child: AppNetworkImage(
                    imageUrl: imgUrl,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => Container(
                      color: palette.surfaceElevated,
                      child: Icon(
                        Icons.content_cut_rounded,
                        color: palette.textMuted,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
        const SizedBox(height: 20),
        Divider(color: palette.divider, height: 1),
        const SizedBox(height: 24),
        BarberReviewTab(barberShop: barberShop),
      ],
    );
  }

  void _openPortfolioPreview(BuildContext context, String imageUrl) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.85),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 3.0,
                child: AppNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  errorWidget: (_, _, _) => const SizedBox(
                    height: 240,
                    child: Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withValues(alpha: 0.6),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(dialogContext),
              ),
            ),
          ],
        ),
      ),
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
