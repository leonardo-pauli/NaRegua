import 'package:flutter/material.dart';

/// Central asset paths and helpers for custom brand/action PNG icons.
class AppIcons {
  AppIcons._();

  static const String googleAsset = 'assets/icons/google_icon.png';
  static const String whatsappAsset = 'assets/icons/whatsapp_icon.png';
  static const String scissorsCombAsset =
      'assets/icons/tesoura_e_pente_icon.png';

  /// Full-color Google "G" icon (no tint applied).
  static Widget google({double size = 20}) {
    return Image.asset(
      googleAsset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
  }

  /// Full-color WhatsApp icon (no tint applied).
  static Widget whatsapp({double size = 20}) {
    return Image.asset(
      whatsappAsset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
  }

  /// Monochrome scissors & comb icon (supports optional [color] tint).
  static Widget scissorsComb({double size = 24, Color? color}) {
    return Image.asset(
      scissorsCombAsset,
      width: size,
      height: size,
      color: color,
      colorBlendMode: color != null ? BlendMode.srcIn : null,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
  }
}
