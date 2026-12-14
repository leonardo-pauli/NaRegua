import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_service_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/barber/domain/utils/shop_share_helper.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_reviews_page.dart';
import 'package:barber_flow/features/home/domain/entities/barber_review.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_review_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final profile = BarberProfileEntity(
    id: 'shop-42',
    ownerId: 'shop-42',
    name: 'Dom Bigode',
    subtitle: 'Corte clássico e barba na toalha quente',
    address: 'Av. Paulista, 1000',
    city: 'São Paulo - SP',
    workingHours: DayWorkingHours.defaultSchedule(),
    services: const [
      ShopServiceEntity(
        id: 's1',
        name: 'Corte Degradê',
        price: 45,
        durationMinutes: 45,
      ),
    ],
  );

  group('ShopShareHelper', () {
    test('builds promotional share message and WhatsApp URI', () {
      final msg = ShopShareHelper.buildShareMessage(profile);
      expect(msg, contains('Dom Bigode'));
      expect(msg, contains('Av. Paulista, 1000'));
      expect(msg, contains('Corte Degradê (R\$ 45,00)'));
      expect(msg, contains('https://nareguabarber12.web.app/barbearia/shop-42'));

      final waUri = ShopShareHelper.buildWhatsAppShareUri(msg);
      expect(waUri.host, 'wa.me');
      expect(waUri.queryParameters['text'], msg);
    });
  });

  group('BarberReviewsPage & BarberReviewTab', () {
    testWidgets('BarberReviewsPage lists reviews and submits barber reply', (
      tester,
    ) async {
      String? repliedShopId;
      String? repliedReviewId;
      String? repliedText;

      final reviews = const [
        BarberReview(
          id: 'rev_1',
          authorName: 'Lucas',
          rating: 5.0,
          comment: 'Corte impecável!',
          authorImageUrl: '',
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: BarberReviewsPage(
            profile: profile,
            reviewsStreamBuilder: (_) => Stream.value(reviews),
            onReply: ({
              required barberShopId,
              required reviewId,
              required reply,
            }) async {
              repliedShopId = barberShopId;
              repliedReviewId = reviewId;
              repliedText = reply;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lucas'), findsOneWidget);
      expect(find.text('Corte impecável!'), findsOneWidget);

      await tester.tap(find.text('Responder'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField),
        'Obrigado pela preferência, Lucas!',
      );
      await tester.tap(find.text('Publicar resposta'));
      await tester.pumpAndSettle();

      expect(repliedShopId, 'shop-42');
      expect(repliedReviewId, 'rev_1');
      expect(repliedText, 'Obrigado pela preferência, Lucas!');
    });

    testWidgets('BarberReviewTab displays barber reply block to clients', (
      tester,
    ) async {
      final shop = BarberShop(
        id: 'shop-42',
        name: 'Dom Bigode',
        subtitle: 'Corte & Barba',
        imageUrl: '',
        address: 'Av. Paulista, 1000',
        distance: '1 km',
        rating: 5.0,
        reviewsCount: 1,
        isOpen: true,
        aboutText: 'Barbearia',
        weekdayHours: '09:00 - 19:00',
        weekendHours: '09:00 - 17:00',
        isSoloBarber: true,
        team: const [],
        services: const [],
        reviews: const [
          BarberReview(
            id: 'rev_1',
            authorName: 'Lucas',
            rating: 5.0,
            comment: 'Excelente atendimento!',
            authorImageUrl: '',
            barberReply: 'Valeu Lucas, te esperamos na próxima!',
          ),
        ],
        availableTimeSlots: const ['09:00'],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: BarberReviewTab(barberShop: shop),
            ),
          ),
        ),
      );

      expect(find.text('Barbearia'), findsWidgets);
      expect(find.byIcon(Icons.subdirectory_arrow_right_rounded), findsOneWidget);
      expect(
        find.text('Valeu Lucas, te esperamos na próxima!'),
        findsOneWidget,
      );
    });
  });
}
