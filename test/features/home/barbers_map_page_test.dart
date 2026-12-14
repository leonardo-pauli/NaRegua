import 'dart:typed_data';

import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/pages/barbers_map_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

class _OfflineTileProvider extends TileProvider {
  // 1x1 transparent PNG
  static final Uint8List _transparentPng = Uint8List.fromList(const [
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
    0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
    0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
    0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
  ]);

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return MemoryImage(_transparentPng);
  }
}

BarberShop _shop({
  required String id,
  required String name,
  required bool isOpen,
  required double lat,
  required double lng,
}) {
  return BarberShop(
    id: id,
    name: name,
    subtitle: 'Corte & Barba',
    imageUrl: '',
    address: 'Rua Teste, 123',
    distance: '1.2 km',
    rating: 4.9,
    reviewsCount: 18,
    isOpen: isOpen,
    isSoloBarber: true,
    aboutText: '',
    weekdayHours: '09:00 - 19:00',
    weekendHours: '09:00 - 17:00',
    latitude: lat,
    longitude: lng,
    team: const [],
    services: const [],
    reviews: const [],
    availableTimeSlots: const [],
  );
}

void main() {
  testWidgets('BarbersMapPage renders OSM map, barber pins, filter, and route/detail actions', (
    tester,
  ) async {
    final shops = [
      _shop(
        id: 'shop-1',
        name: 'Zé Ruela BarberShop',
        isOpen: true,
        lat: -23.5505,
        lng: -46.6333,
      ),
      _shop(
        id: 'shop-2',
        name: 'Corte Fechado',
        isOpen: false,
        lat: -23.5520,
        lng: -46.6350,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: BarbersMapPage(
          shopsOverride: shops,
          tileProvider: _OfflineTileProvider(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 barbearias no mapa'), findsOneWidget);
    expect(find.text('Zé Ruela BarberShop'), findsOneWidget);
    expect(find.text('Traçar rota'), findsOneWidget);
    expect(find.text('Ver barbearia'), findsOneWidget);
    expect(find.text('© OpenStreetMap'), findsOneWidget);

    // Filter only open now
    await tester.tap(find.text('Aberto agora'));
    await tester.pumpAndSettle();

    expect(find.text('1 barbearia no mapa'), findsOneWidget);
  });
}
