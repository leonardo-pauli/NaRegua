import 'package:barber_flow/features/barber/data/models/barber_profile_model.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_service_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_team_member_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DayWorkingHours', () {
    test('validates open and close time range properly', () {
      const valid = DayWorkingHours(
        isOpen: true,
        openTime: '09:00',
        closeTime: '19:00',
      );
      const invalidOrder = DayWorkingHours(
        isOpen: true,
        openTime: '19:00',
        closeTime: '09:00',
      );
      const sameTime = DayWorkingHours(
        isOpen: true,
        openTime: '10:00',
        closeTime: '10:00',
      );
      const closedDay = DayWorkingHours(
        isOpen: false,
        openTime: '19:00',
        closeTime: '09:00',
      );

      expect(valid.isValidTimeRange, isTrue);
      expect(invalidOrder.isValidTimeRange, isFalse);
      expect(sameTime.isValidTimeRange, isFalse);
      expect(closedDay.isValidTimeRange, isTrue);

      const validBreak = DayWorkingHours(
        isOpen: true,
        openTime: '09:00',
        closeTime: '19:00',
        hasBreak: true,
        breakStart: '12:00',
        breakEnd: '13:00',
      );
      const invalidBreak = DayWorkingHours(
        isOpen: true,
        openTime: '09:00',
        closeTime: '19:00',
        hasBreak: true,
        breakStart: '08:00',
        breakEnd: '13:00',
      );
      expect(validBreak.isValidTimeRange, isTrue);
      expect(invalidBreak.isValidTimeRange, isFalse);
      expect(
        validBreak.formattedRange,
        '09:00 - 19:00 • Almoço 12:00 - 13:00',
      );
    });
  });

  group('BarberProfileModel', () {
    test('round-trips through toMap and fromMap with derived summaries', () {
      final model = BarberProfileModel(
        id: 'owner-1',
        ownerId: 'owner-1',
        name: 'Dom Bigode',
        subtitle: 'Clássico e degradê',
        aboutText: 'Atendimento com hora marcada.',
        imageUrl: 'https://example.com/shop.jpg',
        phoneNumber: '+5511999999999',
        address: 'Rua A, 100',
        neighborhood: 'Centro',
        city: 'São Paulo - SP',
        cep: '01001-000',
        isSoloBarber: false,
        isOpen: true,
        onboardingCompleted: true,
        categories: const ['Corte', 'Barba', 'Pigmentação'],
        workingHours: DayWorkingHours.defaultSchedule(),
        services: const [
          ShopServiceEntity(
            id: 'srv-1',
            name: 'Corte Degradê',
            description: 'Acabamento navalhado',
            price: 45.0,
            durationMinutes: 40,
          ),
        ],
        team: const [
          ShopTeamMemberEntity(
            id: 'tm-1',
            name: 'Lucas Rocha',
            role: 'Barbeiro Sênior',
            rating: 4.9,
          ),
        ],
        rating: 4.8,
        reviewsCount: 12,
      );

      final map = model.toMap();
      expect(map['weekdayHours'], '09:00 - 19:00');
      expect(map['weekendHours'], 'Sáb: 09:00 - 17:00');

      final restored = BarberProfileModel.fromMap(map, documentId: 'owner-1');
      expect(restored, equals(model));
    });

    test('falls back safely when optional fields are missing', () {
      final restored = BarberProfileModel.fromMap(
        const {'name': 'Barbearia Minimal'},
        documentId: 'uid-99',
      );

      expect(restored.id, 'uid-99');
      expect(restored.ownerId, 'uid-99');
      expect(restored.name, 'Barbearia Minimal');
      expect(restored.isSoloBarber, isTrue);
      expect(restored.onboardingCompleted, isFalse);
      expect(restored.workingHours.length, 7);
    });
  });
}
