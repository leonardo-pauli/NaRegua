import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/domain/utils/post_service_review_checker.dart';
import 'package:barber_flow/features/booking/presentation/widgets/post_service_review_sheet.dart';
import 'package:barber_flow/features/home/data/models/barber_shop_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AppointmentEntity _buildAppointment({
  required String id,
  required DateTime date,
  required String time,
  int durationMinutes = 30,
  BookingStatus status = BookingStatus.confirmed,
  bool reviewed = false,
  bool reviewDismissed = false,
}) {
  return AppointmentEntity(
    id: id,
    barberShopId: 'shop-1',
    barberShopName: 'Dom Bigode',
    clientId: 'client-1',
    clientName: 'João',
    servicesSummary: 'Corte Tradicional',
    totalPrice: 40,
    totalDurationMinutes: durationMinutes,
    scheduledDate: date,
    scheduledTime: time,
    status: status,
    reviewed: reviewed,
    reviewDismissed: reviewDismissed,
  );
}

void main() {
  group('PostServiceReviewChecker', () {
    test('does not prompt before service duration ends, prompts once elapsed', () {
      final appt = _buildAppointment(
        id: 'a1',
        date: DateTime(2026, 6, 10),
        time: '14:00',
        durationMinutes: 45,
      );

      // 14:30 -> still in progress (ends at 14:45)
      expect(
        PostServiceReviewChecker.findLatestPendingReview(
          [appt],
          now: DateTime(2026, 6, 10, 14, 30),
        ),
        isNull,
      );

      // 14:45 -> service ended
      expect(
        PostServiceReviewChecker.findLatestPendingReview(
          [appt],
          now: DateTime(2026, 6, 10, 14, 45),
        )?.id,
        'a1',
      );

      // 3 weeks later -> still prompts when app is reopened
      expect(
        PostServiceReviewChecker.findLatestPendingReview(
          [appt],
          now: DateTime(2026, 7, 1, 10, 0),
        )?.id,
        'a1',
      );
    });

    test('returns latest finished appointment and ignores cancelled, reviewed, and dismissed', () {
      final older = _buildAppointment(
        id: 'older',
        date: DateTime(2026, 5, 1),
        time: '10:00',
      );
      final latest = _buildAppointment(
        id: 'latest',
        date: DateTime(2026, 6, 10),
        time: '16:00',
      );
      final cancelled = _buildAppointment(
        id: 'cancelled',
        date: DateTime(2026, 6, 12),
        time: '18:00',
        status: BookingStatus.cancelled,
      );
      final reviewed = _buildAppointment(
        id: 'reviewed',
        date: DateTime(2026, 6, 13),
        time: '18:00',
        reviewed: true,
      );
      final dismissed = _buildAppointment(
        id: 'dismissed',
        date: DateTime(2026, 6, 14),
        time: '18:00',
        reviewDismissed: true,
      );

      final result = PostServiceReviewChecker.findLatestPendingReview(
        [older, cancelled, latest, reviewed, dismissed],
        now: DateTime(2026, 6, 20, 12, 0),
      );

      expect(result?.id, 'latest');
    });

    test('computes timeUntilNextReview for upcoming appointment', () {
      final upcoming = _buildAppointment(
        id: 'u1',
        date: DateTime(2026, 6, 10),
        time: '15:00',
        durationMinutes: 30,
      );

      final delay = PostServiceReviewChecker.timeUntilNextReview(
        [upcoming],
        now: DateTime(2026, 6, 10, 15, 20),
      );

      expect(delay, const Duration(minutes: 10, seconds: 1));
    });

    test('calculateUpdatedRating computes 1-decimal average accurately', () {
      final first = PostServiceReviewChecker.calculateUpdatedRating(
        currentRating: 0,
        currentCount: 0,
        newRating: 5,
      );
      expect(first.rating, 5.0);
      expect(first.reviewsCount, 1);

      final second = PostServiceReviewChecker.calculateUpdatedRating(
        currentRating: 4.5,
        currentCount: 2,
        newRating: 5,
      );
      expect(second.rating, 4.7);
      expect(second.reviewsCount, 3);
    });
  });

  group('BarberShopModel reviews mapping', () {
    test('parses reviews list from Firestore map', () {
      final shop = BarberShopModel.fromFirestoreMap(
        {
          'name': 'Dom Bigode',
          'rating': 4.8,
          'reviewsCount': 1,
          'reviews': [
            {
              'id': 'rev_1',
              'authorName': 'Lucas',
              'rating': 5,
              'comment': 'Excelente corte!',
              'authorImageUrl': '',
            },
          ],
        },
        documentId: 'shop-1',
      );

      expect(shop.reviews.length, 1);
      expect(shop.reviews.first.authorName, 'Lucas');
      expect(shop.reviews.first.rating, 5.0);
      expect(shop.reviews.first.comment, 'Excelente corte!');
    });
  });

  group('PostServiceReviewSheet', () {
    testWidgets('submits rating and comment, and supports Ignorar', (
      tester,
    ) async {
      final appt = _buildAppointment(
        id: 'a1',
        date: DateTime(2026, 6, 10),
        time: '14:00',
      );

      double? submittedRating;
      String? submittedComment;
      bool? sheetResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  sheetResult = await showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => PostServiceReviewSheet(
                      appointment: appt,
                      onSubmit: (rating, comment) async {
                        submittedRating = rating;
                        submittedComment = comment;
                      },
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      // Open sheet and test Ignorar
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Como foi seu atendimento?'), findsOneWidget);
      await tester.tap(find.text('Ignorar'));
      await tester.pumpAndSettle();

      expect(sheetResult, isFalse);
      expect(submittedRating, isNull);

      // Re-open sheet, select 5 stars, write comment, submit
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('review_star_5')));
      await tester.pumpAndSettle();
      expect(find.text('Excelente!'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Atendimento nota 10!');
      await tester.tap(find.text('Enviar avaliação'));
      await tester.pumpAndSettle();

      expect(sheetResult, isTrue);
      expect(submittedRating, 5.0);
      expect(submittedComment, 'Atendimento nota 10!');
    });
  });
}
