import 'package:barber_flow/core/presentation/widgets/app_animations.dart';
import 'package:barber_flow/core/presentation/widgets/app_bottom_nav_bar.dart';
import 'package:barber_flow/core/presentation/widgets/creative_ui_widgets.dart';
import 'package:barber_flow/core/theme/app_colors.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/core/theme/theme_controller.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/auth/domain/entities/user_entity.dart';
import 'package:barber_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:barber_flow/features/auth/domain/usecases/get_current_user.dart';
import 'package:barber_flow/features/auth/domain/usecases/reset_password.dart';
import 'package:barber_flow/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:barber_flow/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:barber_flow/features/auth/domain/usecases/sign_in_with_phone.dart';
import 'package:barber_flow/features/auth/domain/usecases/sign_out.dart';
import 'package:barber_flow/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:barber_flow/features/auth/domain/usecases/update_password.dart';
import 'package:barber_flow/features/auth/domain/usecases/update_phone_number.dart';
import 'package:barber_flow/features/auth/domain/usecases/update_profile.dart';
import 'package:barber_flow/features/auth/domain/usecases/verify_otp.dart';
import 'package:barber_flow/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:barber_flow/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  FutureEither<UserEntity?> getCurrentUser() async => const Right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AuthBloc _createTestAuthBloc() {
  final repo = _FakeAuthRepository();
  return AuthBloc(
    SignInWithEmail(repo),
    SignUpWithEmail(repo),
    SignInWithGoogle(repo),
    SignInWithPhone(repo),
    VerifyOtp(repo),
    UpdatePhoneNumber(repo),
    UpdateProfile(repo),
    ResetPassword(repo),
    UpdatePassword(repo),
    GetCurrentUser(repo),
    SignOut(repo),
  );
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ThemeController.instance.setThemeMode(ThemeMode.light);
  });

  tearDown(() async {
    await ThemeController.instance.setThemeMode(ThemeMode.light);
  });

  group('ThemeController & AppTheme', () {
    test('persists and reloads dark, system, and light theme modes', () async {
      await ThemeController.instance.setThemeMode(ThemeMode.dark);
      expect(ThemeController.instance.value, ThemeMode.dark);

      ThemeController.instance.value = ThemeMode.light;
      await ThemeController.instance.load();
      expect(ThemeController.instance.value, ThemeMode.dark);

      await ThemeController.instance.setThemeMode(ThemeMode.system);
      ThemeController.instance.value = ThemeMode.light;
      await ThemeController.instance.load();
      expect(ThemeController.instance.value, ThemeMode.system);
    });

    testWidgets('provides semantic AppPalette in light and dark themes', (
      tester,
    ) async {
      late AppPalette capturedLight;
      late AppPalette capturedDark;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
          home: Builder(
            builder: (context) {
              capturedLight = context.palette;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(capturedLight.scaffold, AppColors.scaffoldBg);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          home: Builder(
            builder: (context) {
              capturedDark = context.palette;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(capturedDark.scaffold, AppColors.darkScaffold);
      expect(capturedDark.textPrimary, AppColors.darkTextPrimary);
    });
  });

  group('Interactive animation primitives', () {
    testWidgets('BouncyTap triggers callback and FadeSlideIn settles cleanly', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: FadeSlideIn(
              child: BouncyTap(
                onTap: () => tapped = true,
                child: const Text('Agendar agora'),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.text('Agendar agora'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets('AnimatedFavoriteHeart toggles state on tap', (tester) async {
      var isFav = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: AnimatedFavoriteHeart(
                isFavorite: isFav,
                onToggle: () => setState(() => isFav = !isFav),
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
      await tester.tap(find.byType(AnimatedFavoriteHeart));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    });

    testWidgets(
      'AnimatedTabStack switches tabs smoothly and keeps inactive tabs offstage',
      (tester) async {
        var currentIndex = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: StatefulBuilder(
              builder: (context, setState) => Scaffold(
                body: AnimatedTabStack(
                  index: currentIndex,
                  children: const [
                    Center(child: Text('Tab Um')),
                    Center(child: Text('Tab Dois')),
                  ],
                ),
                bottomNavigationBar: AppBottomNavBar(
                  currentIndex: currentIndex,
                  onTap: (i) => setState(() => currentIndex = i),
                  items: const [
                    AppBottomNavItem(
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home_rounded,
                      label: 'Início',
                    ),
                    AppBottomNavItem(
                      icon: Icons.person_outline_rounded,
                      activeIcon: Icons.person_rounded,
                      label: 'Perfil',
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(find.text('Tab Um'), findsOneWidget);
        expect(find.text('Tab Dois'), findsNothing);
        expect(find.byIcon(Icons.home_rounded), findsOneWidget);

        await tester.tap(find.text('Perfil'));
        await tester.pumpAndSettle();

        expect(find.text('Tab Dois'), findsOneWidget);
        expect(find.text('Tab Um'), findsNothing);
        expect(find.byIcon(Icons.person_rounded), findsOneWidget);
      },
    );

    testWidgets('AnimatedThemeIcon transitions between dark and light icons', (
      tester,
    ) async {
      var isDark = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: IconButton(
                onPressed: () => setState(() => isDark = !isDark),
                icon: AnimatedThemeIcon(
                  isDark: isDark,
                  color: AppColors.darkNavy,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
      await tester.tap(find.byType(IconButton));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);
    });

    testWidgets(
      'Creative UI primitives render RulerProgressBar, TicketDivider, PulsingOpenBadge, and LayeredEmptyMedallion',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(
              body: Column(
                children: [
                  DarkAmbientGlow(height: 80),
                  RulerProgressBar(currentStep: 2, totalSteps: 4),
                  TicketDivider(
                    notchColor: AppColors.darkScaffold,
                    dashColor: Colors.white24,
                  ),
                  PulsingOpenBadge(isOpen: true),
                  LayeredEmptyMedallion(icon: Icons.event_available_rounded),
                ],
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.byType(RulerProgressBar), findsOneWidget);
        expect(find.byType(TicketDivider), findsOneWidget);
        expect(find.text('Aberto'), findsOneWidget);
        expect(find.byIcon(Icons.event_available_rounded), findsOneWidget);
      },
    );
  });

  group('ProfilePage Appearance Selector', () {
    testWidgets('switches app theme mode when tapping Escuro and Sistema', (
      tester,
    ) async {
      final authBloc = _createTestAuthBloc();
      addTearDown(authBloc.close);

      await tester.pumpWidget(
        ValueListenableBuilder<ThemeMode>(
          valueListenable: ThemeController.instance,
          builder: (_, mode, _) => BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: mode,
              home: const ProfilePage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aparência'), findsOneWidget);
      expect(find.text('Escuro'), findsOneWidget);

      await tester.tap(find.text('Escuro'));
      await tester.pumpAndSettle();
      expect(ThemeController.instance.value, ThemeMode.dark);

      await tester.tap(find.text('Sistema'));
      await tester.pumpAndSettle();
      expect(ThemeController.instance.value, ThemeMode.system);
    });
  });
}
