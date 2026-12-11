import 'package:barber_flow/core/utils/pix_payload_generator.dart';
import 'package:barber_flow/features/booking/presentation/widgets/pix_copy_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PixPayloadGenerator', () {
    test('generates valid EMV BR Code payload with BCB CRC16-CCITT checksum', () {
      final payload = PixPayloadGenerator.generate(
        pixKey: 'contato@dombigode.com.br',
        merchantName: 'Barbearia Dom Bigode',
        merchantCity: 'São Paulo',
        amount: 45.50,
        txId: 'AG12345',
      );

      expect(payload, startsWith('000201'));
      expect(payload, contains('br.gov.bcb.pix'));
      expect(payload, contains('contato@dombigode.com.br'));
      expect(payload, contains('5303986'));
      expect(payload, contains('540545.50'));
      expect(payload, contains('5802BR'));
      expect(payload, contains('5920BARBEARIA DOM BIGODE'));
      expect(payload, contains('6009SAO PAULO'));
      expect(payload, contains('6304'));

      // Verify CRC16 matches the last 4 characters
      final body = payload.substring(0, payload.length - 4);
      final crc = payload.substring(payload.length - 4);
      expect(crc, PixPayloadGenerator.computeCrc16(body));
    });

    test('returns empty string when pixKey is blank', () {
      expect(
        PixPayloadGenerator.generate(
          pixKey: '   ',
          merchantName: 'Dom Bigode',
          amount: 40,
        ),
        isEmpty,
      );
    });
  });

  group('PixCopyCard', () {
    testWidgets('copies generated Pix payload to clipboard on tap', (
      tester,
    ) async {
      String? copiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedText = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: PixCopyCard(
                pixKey: '11999998888',
                merchantName: 'Dom Bigode',
                amount: 60.0,
                barbershopPhone: '11999998888',
              ),
            ),
          ),
        ),
      );

      expect(find.text('Copiar código Pix'), findsOneWidget);
      expect(find.text('Enviar comprovante no WhatsApp'), findsOneWidget);

      await tester.tap(find.text('Copiar código Pix'));
      await tester.pumpAndSettle();

      expect(copiedText, isNotNull);
      expect(copiedText, startsWith('000201'));
      expect(copiedText, contains('11999998888'));
      expect(copiedText, contains('540560.00'));
      expect(find.text('Código Pix copiado!'), findsOneWidget);
    });
  });
}
