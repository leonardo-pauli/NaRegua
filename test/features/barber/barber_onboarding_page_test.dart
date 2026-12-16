import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/auth/domain/entities/user_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/barber_repository.dart';
import 'package:barber_flow/features/barber/domain/usecases/get_my_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/save_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/toggle_shop_open_status.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/pages/barber_onboarding_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeBarberRepository implements BarberRepository {
  BarberProfileEntity? savedProfile;

  @override
  FutureEither<BarberProfileEntity?> getMyBarberShop(String ownerId) async =>
      const Right(null);

  @override
  Stream<BarberProfileEntity?> watchMyBarberShop(String ownerId) =>
      const Stream.empty();

  @override
  FutureEither<BarberProfileEntity> saveBarberShop(
    BarberProfileEntity profile,
  ) async {
    savedProfile = profile;
    return Right(profile);
  }

  @override
  FutureEither<BarberProfileEntity> toggleShopOpenStatus({
    required String ownerId,
    required bool isOpen,
  }) async {
    throw UnimplementedError();
  }
}

void main() {
  testWidgets(
    'BarberOnboardingPage renders Voltar and Finalizar Cadastro on hours step without layout errors',
    (tester) async {
      final repo = _FakeBarberRepository();
      final bloc = BarberShopBloc(
        GetMyBarberShop(repo),
        SaveBarberShop(repo),
        ToggleShopOpenStatus(repo),
      );
      addTearDown(bloc.close);

      const user = UserEntity(
        uid: 'u1',
        name: 'Carlos',
        email: 'carlos@barber.com',
        phoneNumber: '+5511999998888',
        role: 'barber',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: BlocProvider.value(
            value: bloc,
            child: const BarberOnboardingPage(user: user),
          ),
        ),
      );

      // Step 1: Business info
      await tester.enterText(find.byType(TextFormField).first, 'Dom Bigode');
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();

      // Step 2: Address (phone is prefilled from user)
      expect(find.text('Voltar'), findsOneWidget);
      expect(find.text('Avançar'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Ex: Rua das Flores, 123'),
        'Av. Paulista, 1000',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Ex: São Paulo - SP'),
        'São Paulo - SP',
      );
      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();

      // Step 3: Working hours
      expect(find.text('Horários de funcionamento'), findsOneWidget);
      expect(find.text('Voltar'), findsOneWidget);
      expect(find.text('Avançar'), findsOneWidget);

      await tester.tap(find.text('Avançar'));
      await tester.pumpAndSettle();

      // Step 4: Initial services (at least 1 active service required)
      expect(find.text('Serviços iniciais'), findsOneWidget);
      expect(find.text('Voltar'), findsOneWidget);
      expect(find.text('Finalizar Cadastro'), findsOneWidget);

      // Submitting without any service is blocked
      await tester.tap(find.text('Finalizar Cadastro'));
      await tester.pumpAndSettle();
      expect(repo.savedProfile, isNull);
      expect(
        find.text(
          'Adicione pelo menos 1 serviço ativo para finalizar o cadastro.',
        ),
        findsOneWidget,
      );

      // Add a preset service in 1 tap and finish
      await tester.tap(find.text('Corte Tradicional • R\$ 40,00'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Finalizar Cadastro'));
      await tester.pumpAndSettle();

      expect(repo.savedProfile, isNotNull);
      expect(repo.savedProfile!.name, 'Dom Bigode');
      expect(repo.savedProfile!.onboardingCompleted, isTrue);
      expect(repo.savedProfile!.services.length, 1);
      expect(repo.savedProfile!.services.first.name, 'Corte Tradicional');
      expect(repo.savedProfile!.services.first.isActive, isTrue);
    },
  );
}
