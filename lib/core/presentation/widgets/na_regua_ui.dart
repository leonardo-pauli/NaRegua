import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Filete geométrico de precisão — assinatura sutil do "Na Régua" inspirada
/// no alinhamento exato de um corte, substituindo divisores genéricos.
class NaReguaPrecisionRule extends StatelessWidget {
  final double accentWidth;
  final EdgeInsetsGeometry padding;

  const NaReguaPrecisionRule({
    super.key,
    this.accentWidth = 28,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Container(
            width: accentWidth,
            height: 2,
            color: palette.brandOrange,
          ),
          Expanded(
            child: Container(
              height: 1,
              color: palette.divider,
            ),
          ),
        ],
      ),
    );
  }
}

/// Cabeçalho editorial para seções sem necessidade de envolver tudo em cards.
class NaReguaSectionHeader extends StatelessWidget {
  final String title;
  final String? eyebrow;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const NaReguaSectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.actionLabel,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null && eyebrow!.trim().isNotEmpty) ...[
                Text(
                  eyebrow!.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: palette.brandOrange,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                title,
                style: AppTheme.displayStyle(
                  color: palette.textPrimary,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
        if (actionLabel != null && onActionTap != null)
          TextButton(
            onPressed: onActionTap,
            style: TextButton.styleFrom(
              foregroundColor: palette.brandOrange,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel!,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: palette.brandOrange,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: palette.brandOrange,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Etiqueta de status arquitetônica (cantos precisos, cor sólida ou hairline).
class NaReguaStatusTag extends StatelessWidget {
  final String label;
  final Color color;
  final bool solid;
  final bool showDot;
  final bool uppercase;

  const NaReguaStatusTag({
    super.key,
    required this.label,
    required this.color,
    this.solid = false,
    this.showDot = false,
    this.uppercase = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: solid ? 9 : 8,
        vertical: solid ? 4 : 3.5,
      ),
      decoration: BoxDecoration(
        color: solid ? color : color.withValues(alpha: 0.11),
        borderRadius: AppRadius.tag,
        border: solid
            ? null
            : Border.all(color: color.withValues(alpha: 0.28), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: solid ? AppColors.white : color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              uppercase ? label.toUpperCase() : label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: uppercase ? 0.55 : 0.15,
                color: solid ? AppColors.white : color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Indicador editorial limpo sem card ao redor (usado em faixas de métricas).
class NaReguaMetricCell extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final String? caption;

  const NaReguaMetricCell({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
            color: palette.textMuted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.displayStyle(
            color: valueColor ?? palette.textPrimary,
            fontSize: 22,
          ),
        ),
        if (caption != null && caption!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            caption!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11.5, color: palette.textSecondary),
          ),
        ],
      ],
    );
  }
}

/// Logotipo oficial horizontal transparente do Na Régua.
/// - `onDarkSurface: true` (padrão): usa a versão clara (`na_regua_logo.png`)
///   para AppBars roxas, Splash, AuthHeader, banners escuros e sidebars.
/// - `onDarkSurface: false`: adapta automaticamente ao tema atual (versão escura
///   no modo claro e versão clara no modo escuro), sempre sem fundo.
class NaReguaLogo extends StatelessWidget {
  final double height;
  final bool onDarkSurface;

  const NaReguaLogo({
    super.key,
    this.height = 36,
    this.onDarkSurface = true,
  });

  @override
  Widget build(BuildContext context) {
    final useLightVariant =
        onDarkSurface || Theme.of(context).brightness == Brightness.dark;

    return Image.asset(
      useLightVariant
          ? 'assets/brand/na_regua_logo.png'
          : 'assets/brand/na_regua_logo_dark.png',
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: 'Na Régua',
    );
  }
}

/// Ícone oficial 1:1 do Na Régua (`assets/brand/na_regua_icon.png`).
class NaReguaAppIcon extends StatelessWidget {
  final double size;
  final BorderRadius? borderRadius;

  const NaReguaAppIcon({
    super.key,
    this.size = 44,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? AppRadius.control,
      child: Image.asset(
        'assets/brand/na_regua_icon.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        semanticLabel: 'Ícone Na Régua',
      ),
    );
  }
}
