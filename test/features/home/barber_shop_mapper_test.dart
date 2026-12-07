import 'package:barber_flow/features/home/data/models/barber_shop_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BarberShopModel.fromFirestoreMap', () {
    test('maps active services, active team, and generates 30-min time slots', () {
      final shop = BarberShopModel.fromFirestoreMap(
        {
          'id': 'owner-1',
          'name': 'Dom Bigode',
          'subtitle': 'Degradê e Barba',
          'address': 'Rua A, 100',
          'neighborhood': 'Centro',
          'city': 'São Paulo - SP',
          'phoneNumber': '+5511999999999',
          'isOpen': true,
          'isSoloBarber': false,
          'categories': ['Corte', 'Barba'],
          'workingHours': {
            'mon': {
              'isOpen': true,
              'openTime': '09:00',
              'closeTime': '14:00',
              'hasBreak': true,
              'breakStart': '12:00',
              'breakEnd': '13:00',
            },
          },
          'services': [
            {
              'id': 's1',
              'name': 'Corte',
              'price': 45,
              'durationMinutes': 30,
              'isActive': true,
            },
            {
              'id': 's2',
              'name': 'Pausado',
              'price': 30,
              'durationMinutes': 20,
              'isActive': false,
            },
          ],
          'team': [
            {'id': 't1', 'name': 'Lucas', 'role': 'Barbeiro', 'isActive': true},
            {'id': 't2', 'name': 'Inativo', 'role': 'Barbeiro', 'isActive': false},
          ],
        },
        documentId: 'owner-1',
      );

      expect(shop.id, 'owner-1');
      expect(shop.name, 'Dom Bigode');
      expect(shop.address, 'Rua A, 100, Centro, São Paulo - SP');
      expect(shop.services.length, 1);
      expect(shop.services.first.name, 'Corte');
      expect(shop.team.length, 1);
      expect(shop.team.first.name, 'Lucas');
      expect(shop.availableTimeSlots, [
        '09:00',
        '09:30',
        '10:00',
        '10:30',
        '11:00',
        '11:30',
        '13:00',
        '13:30',
      ]);
      expect(shop.imageUrl, BarberShopModel.defaultCoverImage);
    });
  });
}
