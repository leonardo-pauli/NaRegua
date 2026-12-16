import 'package:flutter/foundation.dart';

/// Central source of truth for runtime platform capabilities.
///
/// Detection is strictly based on runtime environment ([kIsWeb] and
/// [defaultTargetPlatform]) — never on screen dimensions — so Android/iOS
/// tablets remain native mobile while mobile/desktop browsers behave as Web.
class PlatformCapabilities {
  PlatformCapabilities._();

  @visibleForTesting
  static bool? debugOverrideIsWeb;

  @visibleForTesting
  static TargetPlatform? debugOverridePlatform;

  @visibleForTesting
  static void resetOverrides() {
    debugOverrideIsWeb = null;
    debugOverridePlatform = null;
  }

  static bool get isWeb => debugOverrideIsWeb ?? kIsWeb;

  static TargetPlatform get targetPlatform =>
      debugOverridePlatform ?? defaultTargetPlatform;

  /// True only when running natively on Android or iOS (including tablets).
  static bool get isNativeMobile =>
      !isWeb &&
      (targetPlatform == TargetPlatform.android ||
          targetPlatform == TargetPlatform.iOS);

  /// Direct camera capture sheet is only offered on native mobile devices.
  /// On Web, file/image selection opens directly without a broken camera sheet.
  static bool get supportsCameraCapture => isNativeMobile;

  /// Local scheduled reminders & FCM mobile notifications are native-mobile only.
  static bool get supportsLocalNotifications => isNativeMobile;

  /// Tactile feedback is only invoked on native mobile devices.
  static bool get supportsHaptics => isNativeMobile;

  /// Native OS geocoder (`geocoding` plugin) only exists on Android/iOS.
  /// Web uses an HTTP fallback (OpenStreetMap Nominatim).
  static bool get supportsNativeGeocoding => isNativeMobile;

  /// External URLs (WhatsApp / Google Maps) open in a new browser tab on Web.
  static bool get prefersNewTabForExternalLinks => isWeb;
}
