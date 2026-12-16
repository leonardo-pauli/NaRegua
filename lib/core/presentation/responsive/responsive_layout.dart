import 'package:barber_flow/core/platform/platform_capabilities.dart';
import 'package:barber_flow/core/presentation/widgets/app_icons.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/features/profile/presentation/widgets/profile_header_section.dart';
import 'package:flutter/material.dart';

/// Visual layout breakpoints paired with [PlatformCapabilities].
///
/// Design contract:
/// - Native Android/iOS phones AND tablets stay in the mobile-first layout.
/// - Mobile browsers (`width < 960`) stay identical to the mobile app.
/// - Desktop Web (`!isNativeMobile && width >= 960`) activates the bespoke
///   desktop website experience.
class ResponsiveLayout {
  ResponsiveLayout._();

  static const double desktopBreakpoint = 960.0;
  static const double wideDesktopBreakpoint = 1240.0;
  static const double maxContentWidth = 1200.0;
  static const double maxFormWidth = 840.0;

  static bool isDesktopWeb(BuildContext context) {
    if (PlatformCapabilities.isNativeMobile) return false;
    return MediaQuery.sizeOf(context).width >= desktopBreakpoint;
  }

  static bool isWideDesktopWeb(BuildContext context) {
    if (PlatformCapabilities.isNativeMobile) return false;
    return MediaQuery.sizeOf(context).width >= wideDesktopBreakpoint;
  }

  /// Suggested grid column count for card listings on desktop vs mobile.
  static int gridColumns(BuildContext context) {
    if (!isDesktopWeb(context)) return 1;
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1180) return 3;
    return 2;
  }
}

/// Centers content inside a comfortable max-width column on Desktop Web
/// while acting as a zero-overhead pass-through on mobile and tablets.
class WebContentContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? desktopPadding;

  const WebContentContainer({
    super.key,
    required this.child,
    this.maxWidth = ResponsiveLayout.maxContentWidth,
    this.desktopPadding,
  });

  @override
  Widget build(BuildContext context) {
    if (!ResponsiveLayout.isDesktopWeb(context)) {
      return child;
    }

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: desktopPadding != null
            ? Padding(padding: desktopPadding!, child: child)
            : child,
      ),
    );
  }
}

/// Split-screen desktop wrapper for authentication pages (Login / Register):
/// editorial brand showcase on the left, clean centered form on the right.
class WebSplitAuthScaffold extends StatelessWidget {
  final String headline;
  final String subtitle;
  final List<String> highlights;
  final Widget formChild;
  final bool showBackButton;

  const WebSplitAuthScaffold({
    super.key,
    required this.headline,
    required this.subtitle,
    required this.highlights,
    required this.formChild,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.scaffold,
      body: Row(
        children: [
          // Left Editorial Brand Showcase
          Expanded(
            flex: 5,
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.purpleHeaderGradient,
              ),
              child: Stack(
                children: [
                  const Positioned.fill(child: BarberPatternOverlay()),
                  Positioned(
                    top: -80,
                    right: -80,
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryOrange.withValues(alpha: 0.14),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 56,
                      vertical: 48,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (showBackButton && Navigator.canPop(context)) ...[
                              IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: Colors.white,
                                ),
                                tooltip: 'Voltar',
                              ),
                              const SizedBox(width: 8),
                            ],
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primaryOrange.withValues(
                                  alpha: 0.2,
                                ),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.primaryOrange.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                              ),
                              child: AppIcons.scissorsComb(
                                size: 22,
                                color: AppColors.primaryOrange,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Na Régua',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryOrange.withValues(
                              alpha: 0.18,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primaryOrange.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                          child: const Text(
                            'Agendamento direto • Pagamento no local',
                            style: TextStyle(
                              color: Color(0xFFFFC085),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          headline,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 16,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 32),
                        ...highlights.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Row(
                              children: [
                                Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryOrange.withValues(
                                      alpha: 0.22,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    color: AppColors.primaryOrange,
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.92,
                                      ),
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '© Na Régua • Plataforma para barbearias e clientes',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.45),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Right Clean Form Panel
          Expanded(
            flex: 6,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 40,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: palette.border),
                      boxShadow: [
                        BoxShadow(
                          color: palette.cardShadow,
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: formChild,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
