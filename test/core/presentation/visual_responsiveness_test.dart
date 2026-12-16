import 'dart:async';

import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/platform/platform_capabilities.dart';
import 'package:barber_flow/core/presentation/responsive/responsive_layout.dart';
import 'package:barber_flow/core/presentation/widgets/app_bottom_nav_bar.dart';
import 'package:barber_flow/core/presentation/widgets/app_toast.dart';
import 'package:barber_flow/core/presentation/widgets/main_shell_page.dart';
import 'package:barber_flow/core/presentation/widgets/web_client_navbar.dart';
import 'package:barber_flow/core/theme/app_theme.dart';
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
import 'package:barber_flow/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:barber_flow/features/auth/presentation/pages/login_page.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/shop_service_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/appointment_repository.dart';
import 'package:barber_flow/features/barber/domain/repositories/barber_repository.dart';
import 'package:barber_flow/features/barber/domain/usecases/create_appointment.dart';
import 'package:barber_flow/features/barber/domain/usecases/get_my_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/reschedule_appointment.dart';
import 'package:barber_flow/features/barber/domain/usecases/save_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/toggle_shop_open_status.dart';
import 'package:barber_flow/features/barber/domain/usecases/update_appointment_status.dart';
import 'package:barber_flow/features/barber/domain/usecases/watch_barber_appointments.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_agenda_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_agenda_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_shell_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/edit_barber_shop_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/manage_services_page.dart';
import 'package:barber_flow/features/barber/presentation/widgets/web_barber_sidebar.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/home/domain/entities/barber_service.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/domain/repositories/home_barbers_repository.dart';
import 'package:barber_flow/features/home/domain/usecases/watch_published_barbers.dart';
import 'package:barber_flow/features/home/presentation/cubit/home_barbers_cubit.dart';
import 'package:barber_flow/features/home/presentation/pages/barber_detail_page.dart';
import 'package:barber_flow/features/home/presentation/widgets/web_barber_grid_card.dart';
import 'package:barber_flow/features/home/presentation/widgets/web_home_view.dart';
import 'package:barber_flow/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeAuthRepo implements AuthRepository {
  @override
  FutureEither<UserEntity?> getCurrentUser() async => const Right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHomeBarbersRepo implements HomeBarbersRepository {
  final List<BarberShop> shops;

  _FakeHomeBarbersRepo(this.shops);

  @override
  Stream<List<BarberShop>> watchPublishedBarbers() => Stream.value(shops);
}

class _FakeBarberRepo implements BarberRepository {
  final BarberProfileEntity profile;

  _FakeBarberRepo(this.profile);

  @override
  FutureEither<BarberProfileEntity?> getMyBarberShop(String ownerId) async =>
      Right(profile);

  @override
  Stream<BarberProfileEntity?> watchMyBarberShop(String ownerId) =>
      const Stream.empty();

  @override
  FutureEither<BarberProfileEntity> saveBarberShop(
    BarberProfileEntity p,
  ) async => Right(p);

  @override
  FutureEither<BarberProfileEntity> toggleShopOpenStatus({
    required String ownerId,
    required bool isOpen,
  }) async => Right(profile.copyWith(isOpen: isOpen));
}

class _FakeAppointmentRepo implements AppointmentRepository {
  @override
  Stream<List<AppointmentEntity>> watchBarberAppointments(String id) =>
      Stream.value(const []);

  @override
  Stream<List<AppointmentEntity>> watchOccupiedSlots(String id) =>
      Stream.value(const []);

  @override
  Stream<List<AppointmentEntity>> watchClientAppointments(String id) =>
      Stream.value(const []);

  @override
  FutureEither<void> createAppointment(AppointmentEntity a) async =>
      const Right(null);

  @override
  FutureEither<void> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTime,
  }) async => const Right(null);

  @override
  FutureEither<void> updateAppointmentStatus({
    required String appointmentId,
    required BookingStatus status,
  }) async => const Right(null);
}

AuthBloc _createAuthBloc() {
  final repo = _FakeAuthRepo();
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

BarberShop _sampleShop() {
  return const BarberShop(
    id: 'shop-web-1',
    name: 'Barbearia Na Régua Studio',
    subtitle: 'Corte & Barboterapia',
    address: 'Av. Paulista, 500',
    distance: '1.1 km',
    rating: 4.9,
    reviewsCount: 42,
    imageUrl: '',
    isOpen: true,
    aboutText: 'Experiência premium para seu corte e barba.',
    weekdayHours: '09:00 - 20:00',
    weekendHours: '09:00 - 16:00',
    isSoloBarber: true,
    availableTimeSlots: ['09:00', '10:00', '14:00'],
    team: [],
    reviews: [],
    services: [
      BarberService(
        id: 's1',
        name: 'Corte Degradê',
        description: 'Acabamento na navalha',
        imageUrl: '',
        price: 55,
        durationMinutes: 30,
      ),
    ],
  );
}

void main() {
  tearDown(() async {
    AppToast.dismissActive();
    PlatformCapabilities.resetOverrides();
    await sl.reset();
  });

  group('ResponsiveLayout contract — Desktop Web vs Mobile Web vs Android Tablet', () {
    Future<bool> evaluateDesktopWeb(
      WidgetTester tester, {
      required Size size,
      required bool isWeb,
      required TargetPlatform platform,
    }) async {
      PlatformCapabilities.debugOverrideIsWeb = isWeb;
      PlatformCapabilities.debugOverridePlatform = platform;
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      late bool result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              result = ResponsiveLayout.isDesktopWeb(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      return result;
    }

    testWidgets('Android Tablet (1280px wide, native) stays mobile-like', (
      tester,
    ) async {
      final isDesktop = await evaluateDesktopWeb(
        tester,
        size: const Size(1280, 800),
        isWeb: false,
        platform: TargetPlatform.android,
      );
      expect(isDesktop, isFalse);
    });

    testWidgets('Mobile Web browser (390px wide) stays identical to mobile app', (
      tester,
    ) async {
      final isDesktop = await evaluateDesktopWeb(
        tester,
        size: const Size(390, 844),
        isWeb: true,
        platform: TargetPlatform.android,
      );
      expect(isDesktop, isFalse);
    });

    testWidgets('Desktop Web browser (1440px wide) activates bespoke desktop layout', (
      tester,
    ) async {
      final isDesktop = await evaluateDesktopWeb(
        tester,
        size: const Size(1440, 900),
        isWeb: true,
        platform: TargetPlatform.windows,
      );
      expect(isDesktop, isTrue);
    });
  });

  group('Desktop Web Client experience', () {
    testWidgets(
      'MainShellPage renders Top Navbar and Hero WebHomeView with 3-col cards on Desktop Web',
      (tester) async {
        PlatformCapabilities.debugOverrideIsWeb = true;
        PlatformCapabilities.debugOverridePlatform = TargetPlatform.windows;
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final authBloc = _createAuthBloc();
        final homeCubit = HomeBarbersCubit(
          WatchPublishedBarbers(_FakeHomeBarbersRepo([_sampleShop()])),
        )..startWatching();
        addTearDown(() {
          authBloc.close();
          homeCubit.close();
        });

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: authBloc),
              BlocProvider.value(value: homeCubit),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const MainShellPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.byType(WebClientNavbar), findsOneWidget);
        expect(find.byType(WebHomeView), findsOneWidget);
        expect(find.byType(WebBarberGridCard), findsOneWidget);
        expect(find.byType(AppBottomNavBar), findsNothing);
        expect(
          find.text('Seu próximo corte,\nsem fila e no horário certo.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'BarberDetailPage renders 2-column desktop layout with right booking sidebar',
      (tester) async {
        PlatformCapabilities.debugOverrideIsWeb = true;
        PlatformCapabilities.debugOverridePlatform = TargetPlatform.windows;
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final authBloc = _createAuthBloc();
        addTearDown(authBloc.close);

        await tester.pumpWidget(
          BlocProvider.value(
            value: authBloc,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: BarberDetailPage(barberShop: _sampleShop()),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Serviços a partir de'), findsOneWidget);
        expect(find.text('Agendar Agora'), findsOneWidget);
        expect(find.text('Falar no WhatsApp'), findsOneWidget);
        expect(find.text('Como chegar (Maps)'), findsOneWidget);
      },
    );
  });

  group('Desktop Web Barber SaaS Console & Split-Screen Auth', () {
    testWidgets(
      'BarberShellPage renders fixed SaaS Sidebar and 2-column Dashboard on Desktop Web',
      (tester) async {
        PlatformCapabilities.debugOverrideIsWeb = true;
        PlatformCapabilities.debugOverridePlatform = TargetPlatform.windows;
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final profile = BarberProfileEntity(
          id: 'barber-1',
          ownerId: 'barber-1',
          name: 'Barbearia Dom Bigode',
          onboardingCompleted: true,
          workingHours: DayWorkingHours.defaultSchedule(),
        );
        final barberRepo = _FakeBarberRepo(profile);
        final apptRepo = _FakeAppointmentRepo();
        sl.registerFactory<BarberAgendaBloc>(
          () => BarberAgendaBloc(
            WatchBarberAppointments(apptRepo),
            UpdateAppointmentStatus(apptRepo),
            CreateAppointment(apptRepo),
            RescheduleAppointment(apptRepo),
          ),
        );

        final authBloc = _createAuthBloc();
        final shopBloc = BarberShopBloc(
          GetMyBarberShop(barberRepo),
          SaveBarberShop(barberRepo),
          ToggleShopOpenStatus(barberRepo),
        );
        addTearDown(() {
          authBloc.close();
          shopBloc.close();
        });

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: authBloc),
              BlocProvider.value(value: shopBloc),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: BarberShellPage(profile: profile),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.byType(WebBarberSidebar), findsOneWidget);
        expect(find.byType(AppBottomNavBar), findsNothing);
        expect(find.text('PRO'), findsOneWidget);
        expect(find.text('GESTÃO RÁPIDA'), findsOneWidget);
        expect(find.text('Painel de Gestão'), findsOneWidget);
      },
    );

    testWidgets('LoginPage renders WebSplitAuthScaffold on Desktop Web', (
      tester,
    ) async {
      PlatformCapabilities.debugOverrideIsWeb = true;
      PlatformCapabilities.debugOverridePlatform = TargetPlatform.windows;
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final authBloc = _createAuthBloc();
      addTearDown(authBloc.close);

      await tester.pumpWidget(
        BlocProvider.value(
          value: authBloc,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const LoginPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(WebSplitAuthScaffold), findsOneWidget);
      expect(find.text('Seu estilo merece\nhorário marcado.'), findsOneWidget);
      expect(find.text('Entrar'), findsOneWidget);
    });

    testWidgets(
      'ForgotPasswordPage renders WebSplitAuthScaffold on Desktop Web',
      (tester) async {
        PlatformCapabilities.debugOverrideIsWeb = true;
        PlatformCapabilities.debugOverridePlatform = TargetPlatform.windows;
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final authBloc = _createAuthBloc();
        addTearDown(authBloc.close);

        await tester.pumpWidget(
          BlocProvider.value(
            value: authBloc,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const ForgotPasswordPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(WebSplitAuthScaffold), findsOneWidget);
        expect(find.text('Esqueceu a senha?'), findsOneWidget);
      },
    );

    testWidgets(
      'BarberAgendaPage, ManageServicesPage and EditBarberShopPage render bespoke Desktop Web layouts without overflow',
      (tester) async {
        PlatformCapabilities.debugOverrideIsWeb = true;
        PlatformCapabilities.debugOverridePlatform = TargetPlatform.windows;
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final profile = BarberProfileEntity(
          id: 'barber-2',
          ownerId: 'barber-2',
          name: 'Zé Ruela BarberShop',
          onboardingCompleted: true,
          workingHours: DayWorkingHours.defaultSchedule(),
          services: const [
            ShopServiceEntity(
              id: 'srv-1',
              name: 'Corte + Barba',
              description: 'Combo completo',
              price: 65,
              durationMinutes: 60,
            ),
          ],
        );
        final barberRepo = _FakeBarberRepo(profile);
        final apptRepo = _FakeAppointmentRepo();
        final shopBloc = BarberShopBloc(
          GetMyBarberShop(barberRepo),
          SaveBarberShop(barberRepo),
          ToggleShopOpenStatus(barberRepo),
        )..add(LoadMyBarberShopEvent(profile.ownerId));
        final agendaBloc = BarberAgendaBloc(
          WatchBarberAppointments(apptRepo),
          UpdateAppointmentStatus(apptRepo),
          CreateAppointment(apptRepo),
          RescheduleAppointment(apptRepo),
        )..add(WatchBarberAgendaEvent(profile.id));
        addTearDown(() {
          shopBloc.close();
          agendaBloc.close();
        });

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: shopBloc),
              BlocProvider.value(value: agendaBloc),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: BarberAgendaPage(barberShopId: profile.id),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Agenda de Clientes'), findsOneWidget);
        expect(find.text('Novo encaixe'), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsNothing);

        await tester.pumpWidget(
          BlocProvider.value(
            value: shopBloc,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const ManageServicesPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Gestão de Serviços'), findsOneWidget);
        expect(find.text('Novo Serviço'), findsOneWidget);
        expect(find.text('Corte + Barba'), findsOneWidget);

        await tester.pumpWidget(
          BlocProvider.value(
            value: shopBloc,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: EditBarberShopPage(profile: profile),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Editar Barbearia'), findsOneWidget);
        expect(find.text('Salvar Alterações'), findsOneWidget);
      },
    );

    testWidgets(
      'ProfilePage renders 2-column Desktop Web Account Overview without overflow',
      (tester) async {
        PlatformCapabilities.debugOverrideIsWeb = true;
        PlatformCapabilities.debugOverridePlatform = TargetPlatform.windows;
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final authBloc = _createAuthBloc();
        addTearDown(authBloc.close);

        await tester.pumpWidget(
          BlocProvider.value(
            value: authBloc,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const ProfilePage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Meu Perfil'), findsOneWidget);
        expect(find.text('Aparência'), findsOneWidget);
        expect(find.text('Configurações'), findsOneWidget);
      },
    );
  });

  group('AppToast — Desktop Web Floating Toast vs Mobile SnackBar', () {
    testWidgets(
      'Desktop Web displays floating top-right Overlay Toast instead of bottom SnackBar',
      (tester) async {
        PlatformCapabilities.debugOverrideIsWeb = true;
        PlatformCapabilities.debugOverridePlatform = TargetPlatform.windows;
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => AppToast.success(
                    context,
                    'Alterações salvas com sucesso!',
                  ),
                  child: const Text('Disparar'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Disparar'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.text('Tudo certo'), findsOneWidget);
        expect(find.text('Alterações salvas com sucesso!'), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);

        AppToast.dismissActive();
        await tester.pump();
      },
    );

    testWidgets('Mobile displays native SnackBar', (tester) async {
      PlatformCapabilities.debugOverrideIsWeb = false;
      PlatformCapabilities.debugOverridePlatform = TargetPlatform.android;
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    AppToast.success(context, 'Salvo no aplicativo!'),
                child: const Text('Disparar'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Disparar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Salvo no aplicativo!'), findsOneWidget);
    });
  });
}
