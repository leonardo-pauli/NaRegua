import 'package:barber_flow/core/platform/platform_capabilities.dart';
import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ExternalLauncher {
  ExternalLauncher._();

  static Uri buildMapsUri({
    required String address,
    double? latitude,
    double? longitude,
  }) {
    final query = (latitude != null && longitude != null)
        ? '$latitude,$longitude'
        : address.trim();
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': query,
    });
  }

  static Uri buildWhatsAppUri({
    required String phoneNumber,
    String? message,
  }) {
    var digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10 || digits.length == 11) {
      digits = '55$digits';
    }
    return Uri.https(
      'wa.me',
      '/$digits',
      message != null && message.trim().isNotEmpty ? {'text': message} : null,
    );
  }

  static Future<void> openMaps(
    BuildContext context, {
    required String address,
    double? latitude,
    double? longitude,
  }) async {
    final uri = buildMapsUri(
      address: address,
      latitude: latitude,
      longitude: longitude,
    );
    await _launch(
      context,
      uri,
      errorMessage: 'Não foi possível abrir o mapa no dispositivo.',
    );
  }

  static Future<void> openWhatsApp(
    BuildContext context, {
    required String phoneNumber,
    String? message,
  }) async {
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      _showError(context, 'Contato da barbearia não disponível.');
      return;
    }

    final uri = buildWhatsAppUri(phoneNumber: digits, message: message);
    await _launch(
      context,
      uri,
      errorMessage: 'Não foi possível abrir o WhatsApp no dispositivo.',
    );
  }

  static Future<void> _launch(
    BuildContext context,
    Uri uri, {
    required String errorMessage,
  }) async {
    try {
      final openInNewTab = PlatformCapabilities.prefersNewTabForExternalLinks;
      final launched = await launchUrl(
        uri,
        mode: openInNewTab
            ? LaunchMode.platformDefault
            : LaunchMode.externalApplication,
        webOnlyWindowName: openInNewTab ? '_blank' : null,
      );
      if (!launched && context.mounted) {
        _showError(context, errorMessage);
      }
    } catch (_) {
      if (context.mounted) {
        _showError(context, errorMessage);
      }
    }
  }

  static void _showError(BuildContext context, String message) {
    AppToast.error(context, message);
  }
}
