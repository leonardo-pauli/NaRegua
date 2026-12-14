import 'dart:typed_data';

import 'package:barber_flow/core/presentation/pages/square_image_crop_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  testWidgets('SquareImageCropPage renders static crop frame, zoom slider, and reset button', (
    tester,
  ) async {
    // Generate a valid 160x100 landscape JPEG in memory
    final raw = img.Image(width: 160, height: 100);
    img.fill(raw, color: img.ColorRgb8(50, 44, 92));
    final sampleBytes = Uint8List.fromList(img.encodeJpg(raw, quality: 80));

    await tester.pumpWidget(
      MaterialApp(
        home: SquareImageCropPage(
          imageBytes: sampleBytes,
          title: 'Enquadrar foto de perfil',
          showCircleGuide: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Enquadrar foto de perfil'), findsOneWidget);
    expect(find.text('Centralizar'), findsOneWidget);
    expect(find.text('Usar esta foto'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);

    // Drag zoom slider and tap Centralizar without errors
    await tester.drag(find.byType(Slider), const Offset(80, 0));
    await tester.pump();
    await tester.tap(find.text('Centralizar'));
    await tester.pump();
  });
}
