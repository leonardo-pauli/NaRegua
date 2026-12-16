import 'package:barber_flow/core/platform/app_scroll_behavior.dart';
import 'package:barber_flow/core/platform/platform_capabilities.dart';
import 'package:barber_flow/core/presentation/widgets/image_upload_field.dart';
import 'package:barber_flow/core/routes/app_router.dart';
import 'package:barber_flow/core/services/location_service.dart';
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
import 'package:barber_flow/features/auth/presentation/bloc/auth_event.dart';
import 'package:barber_flow/features/profile/presentation/pages/profile_page.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:image_picker/image_picker.dart';

class _FakeAuthRepo implements AuthRepository {
  final UserEntity? user;

  _FakeAuthRepo(this.user);

  @override
  FutureEither<UserEntity?> getCurrentUser() async => Right(user);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AuthBloc _buildAuthBloc(UserEntity? user) {
  final repo = _FakeAuthRepo(user);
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
  tearDown(PlatformCapabilities.resetOverrides);

  group('PlatformCapabilities — runtime environment detection (not screen size)', () {
    test('treats native Android (including tablets) as native mobile', () {
      PlatformCapabilities.debugOverrideIsWeb = false;
      PlatformCapabilities.debugOverridePlatform = TargetPlatform.android;

      expect(PlatformCapabilities.isWeb, isFalse);
      expect(PlatformCapabilities.isNativeMobile, isTrue);
      expect(PlatformCapabilities.supportsCameraCapture, isTrue);
      expect(PlatformCapabilities.supportsLocalNotifications, isTrue);
      expect(PlatformCapabilities.supportsHaptics, isTrue);
      expect(PlatformCapabilities.supportsNativeGeocoding, isTrue);
      expect(PlatformCapabilities.prefersNewTabForExternalLinks, isFalse);
    });

    test('treats Web browser (even on Android UA) as Web', () {
      PlatformCapabilities.debugOverrideIsWeb = true;
      PlatformCapabilities.debugOverridePlatform = TargetPlatform.android;

      expect(PlatformCapabilities.isWeb, isTrue);
      expect(PlatformCapabilities.isNativeMobile, isFalse);
      expect(PlatformCapabilities.supportsCameraCapture, isFalse);
      expect(PlatformCapabilities.supportsLocalNotifications, isFalse);
      expect(PlatformCapabilities.supportsHaptics, isFalse);
      expect(PlatformCapabilities.supportsNativeGeocoding, isFalse);
      expect(PlatformCapabilities.prefersNewTabForExternalLinks, isTrue);
    });
  });

  group('Web vs Native photo picker adaptation', () {
    testWidgets('ImageUploadField skips camera bottom sheet on Web', (
      tester,
    ) async {
      PlatformCapabilities.debugOverrideIsWeb = true;
      PlatformCapabilities.debugOverridePlatform = TargetPlatform.android;

      final controller = TextEditingController();
      addTearDown(controller.dispose);
      ImageSource? capturedSource;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: ImageUploadField(
                label: 'Foto',
                folder: 'covers',
                controller: controller,
                onUpload: (source, _) async {
                  capturedSource = source;
                  return 'https://example.com/photo.jpg';
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Enviar foto'));
      await tester.pumpAndSettle();

      expect(find.text('Tirar foto com a câmera'), findsNothing);
      expect(capturedSource, ImageSource.gallery);
      expect(controller.text, 'https://example.com/photo.jpg');
    });

    testWidgets('ImageUploadField shows camera option on native Android', (
      tester,
    ) async {
      PlatformCapabilities.debugOverrideIsWeb = false;
      PlatformCapabilities.debugOverridePlatform = TargetPlatform.android;

      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: ImageUploadField(
                label: 'Foto',
                folder: 'covers',
                controller: controller,
                onUpload: (_, _) async => null,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Enviar foto'));
      await tester.pumpAndSettle();

      expect(find.text('Escolher da galeria'), findsOneWidget);
      expect(find.text('Tirar foto com a câmera'), findsOneWidget);
    });
  });

  group('ProfilePage mobile-only notifications toggle', () {
    const user = UserEntity(
      uid: 'u-web-1',
      name: 'Leonardo',
      email: 'leo@example.com',
      role: 'client',
    );

    testWidgets('hides Notificações toggle on Web', (tester) async {
      PlatformCapabilities.debugOverrideIsWeb = true;
      PlatformCapabilities.debugOverridePlatform = TargetPlatform.android;

      final authBloc = _buildAuthBloc(user)..add(const CheckAuthStatusEvent());
      addTearDown(authBloc.close);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BlocProvider.value(
            value: authBloc,
            child: const ProfilePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Notificações'), findsNothing);
      expect(find.text('Conta'), findsOneWidget);
    });

    testWidgets('shows Notificações toggle on native Android', (tester) async {
      PlatformCapabilities.debugOverrideIsWeb = false;
      PlatformCapabilities.debugOverridePlatform = TargetPlatform.android;

      final authBloc = _buildAuthBloc(user)..add(const CheckAuthStatusEvent());
      addTearDown(authBloc.close);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BlocProvider.value(
            value: authBloc,
            child: const ProfilePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Notificações'), findsOneWidget);
    });
  });

  group('Web geocoding fallback, scroll behavior, and deep links', () {
    test('Nominatim search and reverse JSON parsers extract coordinates and city', () {
      final coords = LocationService.parseNominatimSearchResponse(
        '[{"lat":"-23.561414","lon":"-46.6558819"}]',
      );
      expect(coords, isNotNull);
      expect(coords!.latitude, closeTo(-23.5614, 0.001));
      expect(coords.longitude, closeTo(-46.6558, 0.001));

      final label = LocationService.parseNominatimReverseResponse(
        '{"address":{"suburb":"Pinheiros","city":"São Paulo","state":"São Paulo"}}',
      );
      expect(label, 'Pinheiros, São Paulo');
    });

    test('AppRouter.parseBarberDeepLinkId extracts shop IDs from direct Web URLs', () {
      expect(AppRouter.parseBarberDeepLinkId('/barbearia/shop-42'), 'shop-42');
      expect(
        AppRouter.parseBarberDeepLinkId('/barbearia/shop-42/?ref=whatsapp'),
        'shop-42',
      );
      expect(AppRouter.parseBarberDeepLinkId('/home'), isNull);
      expect(AppRouter.parseBarberDeepLinkId('/barbearia/'), isNull);
    });

    test('AppScrollBehavior enables touch, mouse, and trackpad dragging', () {
      const behavior = AppScrollBehavior();
      expect(
        behavior.dragDevices,
        containsAll([
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
        ]),
      );
    });
  });
}
