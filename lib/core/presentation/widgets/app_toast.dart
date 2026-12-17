import 'dart:async';

import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

enum AppToastType { success, error, warning, info }

/// Platform-adaptive notification feedback:
/// - On Desktop Web: renders a sleek floating top-right Toast card via Overlay
///   (max-width 380px, colored accent bar, icon badge, close button, smooth slide).
/// - On Mobile / Tablet / Mobile Web: renders a clean native floating SnackBar.
class AppToast {
  AppToast._();

  static OverlayEntry? _activeWebEntry;
  static Timer? _dismissTimer;

  static void success(BuildContext context, String message, {String? title}) =>
      show(context, message, type: AppToastType.success, title: title);

  static void error(BuildContext context, String message, {String? title}) =>
      show(context, message, type: AppToastType.error, title: title);

  static void warning(BuildContext context, String message, {String? title}) =>
      show(context, message, type: AppToastType.warning, title: title);

  static void info(BuildContext context, String message, {String? title}) =>
      show(context, message, type: AppToastType.info, title: title);

  static void dismissActive() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _activeWebEntry?.remove();
    _activeWebEntry = null;
  }

  static void show(
    BuildContext context,
    String message, {
    AppToastType type = AppToastType.info,
    String? title,
    Duration duration = const Duration(milliseconds: 3600),
  }) {
    if (!context.mounted) return;

    if (ResponsiveLayout.isDesktopWeb(context)) {
      _showDesktopOverlayToast(
        context,
        message: message,
        type: type,
        title: title,
        duration: duration,
      );
      return;
    }

    final accent = _accentFor(type);
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: accent,
          behavior: SnackBarBehavior.floating,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.control,
          ),
          margin: const EdgeInsets.all(16),
          duration: duration,
        ),
      );
  }

  static void _showDesktopOverlayToast(
    BuildContext context, {
    required String message,
    required AppToastType type,
    String? title,
    required Duration duration,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    dismissActive();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _WebToastCard(
        title: title ?? _defaultTitleFor(type),
        message: message,
        accent: _accentFor(type),
        icon: _iconFor(type),
        onClose: () {
          if (_activeWebEntry == entry) {
            dismissActive();
          }
        },
      ),
    );

    _activeWebEntry = entry;
    overlay.insert(entry);
    _dismissTimer = Timer(duration, () {
      if (_activeWebEntry == entry) {
        dismissActive();
      }
    });
  }

  static Color _accentFor(AppToastType type) {
    switch (type) {
      case AppToastType.success:
        return AppColors.success;
      case AppToastType.error:
        return AppColors.error;
      case AppToastType.warning:
        return AppColors.primaryOrange;
      case AppToastType.info:
        return AppColors.darkNavy;
    }
  }

  static IconData _iconFor(AppToastType type) {
    switch (type) {
      case AppToastType.success:
        return Icons.check_circle_rounded;
      case AppToastType.error:
        return Icons.error_rounded;
      case AppToastType.warning:
        return Icons.warning_rounded;
      case AppToastType.info:
        return Icons.info_rounded;
    }
  }

  static String _defaultTitleFor(AppToastType type) {
    switch (type) {
      case AppToastType.success:
        return 'Tudo certo';
      case AppToastType.error:
        return 'Ops, algo deu errado';
      case AppToastType.warning:
        return 'Atenção';
      case AppToastType.info:
        return 'Aviso';
    }
  }
}

class _WebToastCard extends StatefulWidget {
  final String title;
  final String message;
  final Color accent;
  final IconData icon;
  final VoidCallback onClose;

  const _WebToastCard({
    required this.title,
    required this.message,
    required this.accent,
    required this.icon,
    required this.onClose,
  });

  @override
  State<_WebToastCard> createState() => _WebToastCardState();
}

class _WebToastCardState extends State<_WebToastCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..forward();
    _slide = Tween<Offset>(
      begin: const Offset(0.18, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Positioned(
      top: 24,
      right: 24,
      child: SafeArea(
        child: SlideTransition(
          position: _slide,
          child: FadeTransition(
            opacity: _fade,
            child: Material(
              color: Colors.transparent,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380, minWidth: 280),
                child: Container(
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: AppRadius.control,
                    border: Border.all(color: palette.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.09),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(width: 3, color: widget.accent),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: widget.accent.withValues(alpha: 0.12),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: Icon(
                                    widget.icon,
                                    color: widget.accent,
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        widget.title,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        widget.message,
                                        style: TextStyle(
                                          fontSize: 13,
                                          height: 1.35,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                InkWell(
                                  onTap: widget.onClose,
                                  borderRadius: BorderRadius.circular(8),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: palette.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
