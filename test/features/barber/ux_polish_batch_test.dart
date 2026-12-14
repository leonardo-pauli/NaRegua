import 'package:barber_flow/core/presentation/widgets/shop_cover_placeholder.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/home/data/models/barber_shop_model.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Automatic working hours status & manual override', () {
    final schedule = const {
      'mon': DayWorkingHours(
        isOpen: true,
        openTime: '08:00',
        closeTime: '18:00',
        hasBreak: true,
        breakStart: '12:00',
        breakEnd: '13:00',
      ),
      'sun': DayWorkingHours(
        isOpen: false,
        openTime: '09:00',
        closeTime: '13:00',
      ),
    };

    test('opens and closes automatically based on schedule and break', () {
      // Monday 07:00 -> closed (opens at 08:00)
      expect(
        DayWorkingHours.isOpenAt(schedule, DateTime(2026, 6, 15, 7, 0)),
        isFalse,
      );
      // Monday 08:00 -> open
      expect(
        DayWorkingHours.isOpenAt(schedule, DateTime(2026, 6, 15, 8, 0)),
        isTrue,
      );
      // Monday 12:30 -> closed (lunch break)
      expect(
        DayWorkingHours.isOpenAt(schedule, DateTime(2026, 6, 15, 12, 30)),
        isFalse,
      );
      // Monday 18:00 -> closed
      expect(
        DayWorkingHours.isOpenAt(schedule, DateTime(2026, 6, 15, 18, 0)),
        isFalse,
      );
      // Sunday 10:00 -> closed
      expect(
        DayWorkingHours.isOpenAt(schedule, DateTime(2026, 6, 14, 10, 0)),
        isFalse,
      );
    });

    test('allows manual override for today and resets automatically next day', () {
      final monday7am = DateTime(2026, 6, 15, 7, 0);
      final tuesday7am = DateTime(2026, 6, 16, 7, 0);

      // Opened manually outside hours on Monday
      expect(
        DayWorkingHours.resolveEffectiveOpenStatus(
          schedule: schedule,
          fallbackIsOpen: true,
          manualOverride: 'open',
          manualOverrideDate: '2026-06-15',
          now: monday7am,
        ),
        isTrue,
      );

      // Next day (Tuesday 07:00) -> old Monday override expires automatically
      expect(
        DayWorkingHours.resolveEffectiveOpenStatus(
          schedule: schedule,
          fallbackIsOpen: true,
          manualOverride: 'open',
          manualOverrideDate: '2026-06-15',
          now: tuesday7am,
        ),
        isFalse,
      );
    });
  });

  group('No mocked images for shops or services without photos', () {
    test('BarberShopModel keeps empty imageUrl for cover and services', () {
      final shop = BarberShopModel.fromFirestoreMap(
        {
          'name': 'Dom Bigode',
          'imageUrl': '',
          'services': [
            {
              'id': 's1',
              'name': 'Corte Personalizado',
              'price': 45,
              'durationMinutes': 30,
              'imageUrl': '',
              'isActive': true,
            },
          ],
        },
        documentId: 'shop-1',
      );

      expect(shop.imageUrl, isEmpty);
      expect(shop.services.first.imageUrl, isEmpty);
    });

    testWidgets('BarberCard renders purple ShopCoverPlaceholder when imageUrl is empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BarberCard(
              name: 'Dom Bigode',
              address: 'Centro',
              rating: 5.0,
              distance: '500 m',
              imageUrl: '',
            ),
          ),
        ),
      );

      expect(find.byType(ShopCoverPlaceholder), findsOneWidget);
    });
  });
}
