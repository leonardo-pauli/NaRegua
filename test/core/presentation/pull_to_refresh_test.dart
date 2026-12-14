import 'package:barber_flow/core/presentation/widgets/app_refresh_indicator.dart';
import 'package:barber_flow/features/booking/presentation/pages/my_bookings_page.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    bookingStore.clear();
    bookingStore.attachRefreshHandler(null);
  });

  tearDown(() {
    bookingStore.attachRefreshHandler(null);
  });

  testWidgets('AppRefreshIndicator + ScrollableRefreshEmpty triggers onRefresh on drag', (
    tester,
  ) async {
    var refreshCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppRefreshIndicator(
            onRefresh: () async {
              refreshCount++;
            },
            child: const ScrollableRefreshEmpty(
              child: Text('Nenhum item'),
            ),
          ),
        ),
      ),
    );

    await tester.fling(find.text('Nenhum item'), const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(refreshCount, 1);
  });

  testWidgets('MyBookingsPage invokes bookingStore.refresh on pull-to-refresh even when empty', (
    tester,
  ) async {
    var refreshCalled = false;
    bookingStore.attachRefreshHandler(() async {
      refreshCalled = true;
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: MyBookingsPage(showBackButton: false),
      ),
    );

    await tester.fling(
      find.text('Nenhum agendamento ativo'),
      const Offset(0, 300),
      1000,
    );
    await tester.pumpAndSettle();

    expect(refreshCalled, isTrue);
  });
}
