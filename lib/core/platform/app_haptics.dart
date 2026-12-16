import 'package:barber_flow/core/platform/platform_capabilities.dart';
import 'package:flutter/services.dart';

/// Platform-aware wrapper around [HapticFeedback] that no-ops safely on Web
/// and desktop while preserving tactile feedback on native Android/iOS.
class AppHaptics {
  AppHaptics._();

  static void lightImpact() {
    if (!PlatformCapabilities.supportsHaptics) return;
    HapticFeedback.lightImpact();
  }

  static void selectionClick() {
    if (!PlatformCapabilities.supportsHaptics) return;
    HapticFeedback.selectionClick();
  }
}
