import 'package:barber_flow/core/utils/external_launcher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExternalLauncher', () {
    test('builds Google Maps URI with coordinates when available', () {
      final uri = ExternalLauncher.buildMapsUri(
        address: 'Av. Paulista, 1000',
        latitude: -23.5649,
        longitude: -46.6520,
      );

      expect(uri.host, 'www.google.com');
      expect(uri.queryParameters['api'], '1');
      expect(uri.queryParameters['query'], '-23.5649,-46.652');
    });

    test('falls back to address when coordinates are absent', () {
      final uri = ExternalLauncher.buildMapsUri(
        address: '  Av. Paulista, 1000 - São Paulo  ',
      );

      expect(uri.queryParameters['query'], 'Av. Paulista, 1000 - São Paulo');
    });

    test('builds WhatsApp URI normalizing Brazilian phone numbers and message', () {
      final uri = ExternalLauncher.buildWhatsAppUri(
        phoneNumber: '(11) 99999-8888',
        message: 'Olá, quero confirmar meu horário',
      );

      expect(uri.host, 'wa.me');
      expect(uri.path, '/5511999998888');
      expect(uri.queryParameters['text'], 'Olá, quero confirmar meu horário');
    });

    test('preserves country code when already present in phone number', () {
      final uri = ExternalLauncher.buildWhatsAppUri(
        phoneNumber: '+55 11 98888-7777',
      );

      expect(uri.path, '/5511988887777');
      expect(uri.queryParameters.containsKey('text'), isFalse);
    });
  });
}
