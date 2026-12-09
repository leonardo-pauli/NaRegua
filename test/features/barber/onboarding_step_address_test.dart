import 'package:barber_flow/core/services/location_service.dart';
import 'package:barber_flow/features/barber/presentation/widgets/onboarding_step_address.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

void main() {
  testWidgets(
      'OnboardingStepAddress auto-fills street, neighborhood and city on 8-digit CEP without manual buttons',
      (tester) async {
    final formKey = GlobalKey<FormState>();
    final phoneController = TextEditingController();
    final cepController = TextEditingController();
    final addressController = TextEditingController();
    final neighborhoodController = TextEditingController();
    final cityController = TextEditingController();
    final imageUrlController = TextEditingController();

    double? savedLat;
    double? savedLng;
    var lookupCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: OnboardingStepAddress(
              formKey: formKey,
              phoneController: phoneController,
              cepController: cepController,
              addressController: addressController,
              neighborhoodController: neighborhoodController,
              cityController: cityController,
              imageUrlController: imageUrlController,
              phoneFormatter: MaskTextInputFormatter(mask: '(##) #####-####'),
              cepFormatter: MaskTextInputFormatter(mask: '#####-###'),
              onCoordinatesChanged: (lat, lng) {
                savedLat = lat;
                savedLng = lng;
              },
              cepLookup: (digits) async {
                lookupCalls++;
                if (digits == '01310100') {
                  return const CepAddress(
                    cep: '01310-100',
                    street: 'Avenida Paulista',
                    neighborhood: 'Bela Vista',
                    city: 'São Paulo',
                    uf: 'SP',
                  );
                }
                return null;
              },
              addressGeocoder: (_) async => (
                latitude: -23.5614,
                longitude: -46.6559,
              ),
            ),
          ),
        ),
      ),
    );

    // Manual CEP and GPS buttons must not exist
    expect(find.text('Buscar CEP'), findsNothing);
    expect(find.textContaining('GPS'), findsNothing);

    // Partial CEP does not trigger lookup
    final cepField = find.widgetWithText(TextFormField, '00000-000');
    await tester.enterText(cepField, '01310');
    await tester.pumpAndSettle();
    expect(lookupCalls, 0);

    // Full 8-digit CEP triggers automatic lookup and populates fields
    await tester.enterText(cepField, '01310100');
    await tester.pumpAndSettle();

    expect(lookupCalls, 1);
    expect(addressController.text, 'Avenida Paulista');
    expect(neighborhoodController.text, 'Bela Vista');
    expect(cityController.text, 'São Paulo - SP');
    expect(savedLat, -23.5614);
    expect(savedLng, -46.6559);
  });
}
