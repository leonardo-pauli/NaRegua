import 'package:barber_flow/core/presentation/widgets/image_upload_field.dart';
import 'package:barber_flow/core/services/image_upload_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  test('ImageUploadService.buildStoragePath generates clean owner-scoped paths', () {
    final path = ImageUploadService.buildStoragePath(
      ownerId: 'owner-123',
      folder: '/services/',
      timestampMs: 1700000000000,
    );
    expect(path, 'barbers/owner-123/services/img_1700000000000.jpg');
  });

  testWidgets('ImageUploadField picks from gallery, updates controller, and removes photo', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    ImageSource? receivedSource;
    String? receivedFolder;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: ImageUploadField(
              label: 'Foto de capa',
              folder: 'cover',
              controller: controller,
              onUpload: (source, folder) async {
                receivedSource = source;
                receivedFolder = folder;
                return 'https://example.com/cover.jpg';
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Enviar foto'), findsOneWidget);
    expect(find.text('Ou colar URL'), findsNothing);

    await tester.tap(find.text('Enviar foto'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Escolher da galeria'));
    await tester.pumpAndSettle();

    expect(receivedSource, ImageSource.gallery);
    expect(receivedFolder, 'cover');
    expect(controller.text, 'https://example.com/cover.jpg');
    expect(find.text('Trocar foto'), findsOneWidget);
    expect(find.text('Remover foto'), findsOneWidget);

    await tester.tap(find.text('Remover foto'));
    await tester.pumpAndSettle();

    expect(controller.text, isEmpty);
    expect(find.text('Enviar foto'), findsOneWidget);
    expect(find.text('Ou colar URL'), findsNothing);
  });
}
