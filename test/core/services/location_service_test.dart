import 'dart:convert';

import 'package:barber_flow/core/services/location_service.dart';
import 'package:barber_flow/features/home/domain/entities/mock_barber_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('LocationService', () {
    test('calculates Haversine distance and formats meters/km cleanly', () {
      // Av. Paulista (-23.5649, -46.6520) to Pinheiros (-23.5665, -46.6820) ~ 3.06 km
      final km = LocationService.distanceKmBetween(
        lat1: -23.5649,
        lng1: -46.6520,
        lat2: -23.5665,
        lng2: -46.6820,
      );

      expect(km, greaterThan(2.5));
      expect(km, lessThan(3.5));
      expect(LocationService.formatDistance(0.35), '350 m');
      expect(LocationService.formatDistance(1.42), '1.4 km');
      expect(LocationService.formatDistance(12.4), '12 km');
    });

    test('applyRealDistances enriches shops and sorts nearest first', () {
      // User right at Pinheiros (-23.5665, -46.6820), where mock shop '2' is located
      const userLoc = UserLocation(
        latitude: -23.5665,
        longitude: -46.6820,
        cityLabel: 'Pinheiros, São Paulo',
      );

      final enriched = LocationService.applyRealDistances(
        mockBarberShops,
        userLoc,
      );

      expect(enriched.first.id, '2');
      expect(enriched.first.distanceKm, lessThan(0.1));
      expect(enriched.first.distance, '0 m');
      expect(enriched[1].distanceKm, greaterThan(enriched.first.distanceKm));
    });

    test('fetchAddressByCep parses ViaCEP response and handles errors', () async {
      final client = MockClient((request) async {
        if (request.url.path.contains('01310100')) {
          return http.Response(
            jsonEncode({
              'cep': '01310-100',
              'logradouro': 'Avenida Paulista',
              'bairro': 'Bela Vista',
              'localidade': 'São Paulo',
              'uf': 'SP',
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'erro': true}), 200);
      });

      final valid = await LocationService.fetchAddressByCep(
        '01310-100',
        client: client,
      );
      expect(valid, isNotNull);
      expect(valid!.street, 'Avenida Paulista');
      expect(valid.neighborhood, 'Bela Vista');
      expect(valid.cityWithUf, 'São Paulo - SP');

      final invalid = await LocationService.fetchAddressByCep(
        '99999-999',
        client: client,
      );
      expect(invalid, isNull);

      final tooShort = await LocationService.fetchAddressByCep(
        '123',
        client: client,
      );
      expect(tooShort, isNull);
    });
  });
}
