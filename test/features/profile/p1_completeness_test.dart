import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/auth/domain/entities/user_entity.dart';
import 'package:barber_flow/features/auth/domain/repositories/auth_repository.dart';
import 'package:barber_flow/features/auth/domain/usecases/delete_account.dart';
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
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/barber/domain/utils/shop_share_helper.dart';
import 'package:barber_flow/features/home/domain/entities/barber_service.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_about_tab.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_detail_header.dart';
import 'package:barber_flow/features/profile/presentation/pages/account_page.dart';
import 'package:barber_flow/features/profile/presentation/pages/help_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeAuthRepository implements AuthRepository {
  final UserEntity? currentUser;
  bool deleteCalled = false;
  String? receivedDeletePassword;

  _FakeAuthRepository(this.currentUser);

  @override
  FutureEither<UserEntity?> getCurrentUser() async => Right(currentUser);

  @override
  FutureEither<void> deleteAccount({String? password}) async {
    deleteCalled = true;
    receivedDeletePassword = password;
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AuthBloc _createTestAuthBloc(_FakeAuthRepository repo) {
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
    DeleteAccount(repo),
  );
}

BarberShop _sampleShop({String? aboutText}) {
  return BarberShop(
    id: 'shop-p1',
    name: 'Barbearia Estilo Real',
    subtitle: 'Cortes modernos e clássicos',
    address: 'Av. Paulista, 1000',
    distance: '800 m',
    rating: 4.8,
    reviewsCount: 34,
    imageUrl: '',
    isOpen: true,
    aboutText:
        aboutText ??
        'Somos uma barbearia focada em atendimento personalizado, ambiente climatizado, bebidas cortesia e profissionais experientes em degradê, navalhado e barboterapia completa.',
    weekdayHours: '09:00 - 20:00',
    weekendHours: '09:00 - 16:00',
    isSoloBarber: true,
    availableTimeSlots: const ['09:00', '10:00'],
    team: const [],
    reviews: const [],
    services: const [
      BarberService(
        id: 's1',
        name: 'Corte Degradê',
        description: 'Acabamento na navalha',
        imageUrl: '',
        price: 50,
        durationMinutes: 30,
      ),
    ],
  );
}

void main() {
  group('P1.1 — BarberDetailHeader Share & BarberAboutTab Ler mais', () {
    test('ShopShareHelper builds complete message for BarberShop', () {
      final shop = _sampleShop();
      final msg = ShopShareHelper.buildBarberShopShareMessage(shop);

      expect(msg, contains('Barbearia Estilo Real'));
      expect(msg, contains('Av. Paulista, 1000'));
      expect(msg, contains('Corte Degradê'));
      expect(msg, contains(ShopShareHelper.buildShopLink('shop-p1')));
    });

    testWidgets('BarberDetailHeader Compartilhar opens share modal sheet', (
      tester,
    ) async {
      final shop = _sampleShop();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: BarberDetailHeader(
                barberShop: shop,
                showCoverImage: false,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Compartilhar'));
      await tester.pumpAndSettle();

      expect(find.text('Compartilhar Barbearia'), findsOneWidget);
      expect(find.text('Enviar no WhatsApp'), findsOneWidget);
      expect(find.text('Copiar mensagem e link'), findsOneWidget);
    });

    testWidgets('BarberAboutTab toggles Ler mais and Ler menos', (
      tester,
    ) async {
      final shop = _sampleShop();
      final repo = _FakeAuthRepository(null);
      final authBloc = _createTestAuthBloc(repo);
      addTearDown(authBloc.close);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BlocProvider.value(
            value: authBloc,
            child: Scaffold(
              body: SingleChildScrollView(
                child: BarberAboutTab(barberShop: shop),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ler mais'), findsOneWidget);
      expect(find.text('Ler menos'), findsNothing);

      await tester.tap(find.text('Ler mais'));
      await tester.pumpAndSettle();

      expect(find.text('Ler menos'), findsOneWidget);
      expect(find.text('Ler mais'), findsNothing);

      await tester.tap(find.text('Ler menos'));
      await tester.pumpAndSettle();

      expect(find.text('Ler mais'), findsOneWidget);
    });
  });

  group('P1.2 — HelpPage real submission & form validation', () {
    testWidgets('HelpPage validates fields and submits support ticket payload', (
      tester,
    ) async {
      const user = UserEntity(
        uid: 'user-help-1',
        name: 'Leonardo Pauli',
        email: 'leo@example.com',
        role: 'client',
      );
      final repo = _FakeAuthRepository(user);
      final authBloc = _createTestAuthBloc(repo)
        ..add(const CheckAuthStatusEvent());
      addTearDown(authBloc.close);

      Map<String, dynamic>? submittedPayload;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BlocProvider.value(
            value: authBloc,
            child: HelpPage(
              onSubmitTicket: (data) async {
                submittedPayload = data;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Select topic chip
      await tester.tap(find.text('Minha Conta'));
      await tester.pumpAndSettle();

      // Submitting without description fails validation
      final submitBtn = find.text('Enviar Mensagem');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();
      expect(submittedPayload, isNull);
      expect(
        find.text('Descreva sua dúvida com pelo menos 10 caracteres'),
        findsOneWidget,
      );

      // Fill description and submit
      await tester.enterText(
        find.widgetWithText(
          TextFormField,
          'Descreva detalhadamente como podemos te ajudar...',
        ),
        'Preciso de ajuda para atualizar meu telefone.',
      );
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(submittedPayload, isNotNull);
      expect(submittedPayload!['userId'], 'user-help-1');
      expect(submittedPayload!['category'], 'Minha Conta');
      expect(submittedPayload!['status'], 'open');
      expect(
        submittedPayload!['message'],
        'Preciso de ajuda para atualizar meu telefone.',
      );
    });
  });

  group('P1.4 — AccountPage delete account flow', () {
    testWidgets('AccountPage requires EXCLUIR confirmation and deletes account', (
      tester,
    ) async {
      const user = UserEntity(
        uid: 'user-del-1',
        name: 'Carlos Teste',
        email: 'carlos@example.com',
        role: 'client',
      );
      final repo = _FakeAuthRepository(user);
      final authBloc = _createTestAuthBloc(repo)
        ..add(const CheckAuthStatusEvent());
      addTearDown(authBloc.close);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BlocProvider.value(
            value: authBloc,
            child: const AccountPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final deleteBtn = find.text('Excluir minha conta');
      await tester.ensureVisible(deleteBtn);
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();

      expect(find.text('Excluir conta permanentemente'), findsOneWidget);

      // Confirm button disabled before typing EXCLUIR
      final dialogConfirmBtn = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Excluir conta'),
      );
      expect(dialogConfirmBtn.onPressed, isNull);

      await tester.enterText(
        find.widgetWithText(TextField, 'EXCLUIR'),
        'EXCLUIR',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Opcional para login com Google'),
        'MinhaSenha123',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Excluir conta'));
      await tester.pumpAndSettle();

      expect(repo.deleteCalled, isTrue);
      expect(repo.receivedDeletePassword, 'MinhaSenha123');
      expect(authBloc.state, isA<AuthAccountDeleted>());
    });
  });
}
