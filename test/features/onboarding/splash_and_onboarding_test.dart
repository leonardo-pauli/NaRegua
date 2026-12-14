import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/features/onboarding/data/onboarding_storage.dart';
import 'package:barber_flow/features/onboarding/presentation/pages/barber_tour_page.dart';
import 'package:barber_flow/features/onboarding/presentation/pages/client_onboarding_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('OnboardingStorage', () {
    test('persists client onboarding and per-barber tour flags', () async {
      expect(await OnboardingStorage.hasSeenClientOnboarding(), isFalse);
      await OnboardingStorage.markClientOnboardingSeen();
      expect(await OnboardingStorage.hasSeenClientOnboarding(), isTrue);

      expect(await OnboardingStorage.hasSeenBarberTour('barber-1'), isFalse);
      expect(await OnboardingStorage.hasSeenBarberTour('barber-2'), isFalse);

      await OnboardingStorage.markBarberTourSeen('barber-1');
      expect(await OnboardingStorage.hasSeenBarberTour('barber-1'), isTrue);
      expect(await OnboardingStorage.hasSeenBarberTour('barber-2'), isFalse);
    });
  });

  group('ClientOnboardingPage', () {
    testWidgets('walks through slides and offers Register, Login, and Guest on last slide', (
      tester,
    ) async {
      var enteredHome = false;

      await tester.pumpWidget(
        MaterialApp(
          routes: {
            AppRouter.home: (_) {
              enteredHome = true;
              return const Scaffold(body: Text('HOME_SCREEN'));
            },
          },
          home: const ClientOnboardingPage(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Encontre barbearias perto de você'), findsOneWidget);

      // Tap Pular to jump straight to final choice slide
      await tester.tap(find.text('Pular'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Como você prefere entrar?'), findsOneWidget);
      expect(find.text('Criar minha conta'), findsOneWidget);
      expect(find.text('Já tenho conta (Entrar)'), findsOneWidget);
      expect(find.text('Explorar como visitante'), findsOneWidget);

      await tester.tap(find.text('Explorar como visitante'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(enteredHome, isTrue);
      expect(await OnboardingStorage.hasSeenClientOnboarding(), isTrue);
    });
  });

  group('BarberTourPage', () {
    testWidgets('shows barber guide slides and marks tour complete', (
      tester,
    ) async {
      var completed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: BarberTourPage(
            userId: 'barber-42',
            shopName: 'Dom Bigode',
            onCompleted: () => completed = true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Guia do Barbeiro'), findsOneWidget);
      expect(find.text('Sua barbearia no piloto automático'), findsOneWidget);

      // Advance through the 5 slides
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.text('Próximo'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
      }

      expect(find.text('Ir para meu Painel'), findsOneWidget);
      await tester.tap(find.text('Ir para meu Painel'));
      await tester.pump(const Duration(milliseconds: 200));

      expect(completed, isTrue);
      expect(await OnboardingStorage.hasSeenBarberTour('barber-42'), isTrue);
    });
  });
}
