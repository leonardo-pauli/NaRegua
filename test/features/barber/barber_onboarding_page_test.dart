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
  }) async => Right(savedProfile!);
}

void main() {
  testWidgets('BarberOnboardingPage validates and completes 3-step flow', (
    tester,
  ) async {
    final repo = _FakeBarberRepository();
    final bloc = BarberShopBloc(
      GetMyBarberShop(repo),
      SaveBarberShop(repo),
      ToggleShopOpenStatus(repo),
    );
    addTearDown(bloc.close);

    const barberUser = UserEntity(
      uid: 'barber-1',
      name: 'João',
      email: 'joao@barber.com',
      phoneNumber: '+5511988887777',
      role: 'barber',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: bloc,
          child: const BarberOnboardingPage(user: barberUser),
        ),
      ),
    );

    expect(find.text('Passo 1 de 3'), findsOneWidget);

    // Step 1 validation fails without name
    await tester.tap(find.text('Avançar'));
    await tester.pumpAndSettle();
    expect(find.text('Passo 1 de 3'), findsOneWidget);

    // Fill Step 1 name and advance
    await tester.enterText(find.byType(TextFormField).first, 'Dom Bigode');
    await tester.tap(find.text('Avançar'));
    await tester.pumpAndSettle();

    expect(find.text('Passo 2 de 3'), findsOneWidget);

    // Fill Step 2 required fields (phone is pre-filled from user)
    final step2Fields = find.byType(TextFormField);
    await tester.enterText(step2Fields.at(2), 'Rua das Flores, 123');
    await tester.enterText(step2Fields.at(4), 'São Paulo - SP');

    await tester.tap(find.text('Avançar'));
    await tester.pumpAndSettle();

    expect(find.text('Passo 3 de 3'), findsOneWidget);
    expect(find.text('Finalizar Cadastro'), findsOneWidget);

    await tester.tap(find.text('Finalizar Cadastro'));
    await tester.pumpAndSettle();

    expect(repo.savedProfile, isNotNull);
    expect(repo.savedProfile!.name, 'Dom Bigode');
    expect(repo.savedProfile!.onboardingCompleted, isTrue);
    expect(repo.savedProfile!.ownerId, 'barber-1');
  });
}
