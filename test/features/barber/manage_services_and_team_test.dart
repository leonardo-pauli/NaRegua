import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/barber_repository.dart';
import 'package:barber_flow/features/barber/domain/usecases/get_my_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/save_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/toggle_shop_open_status.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/pages/manage_services_page.dart';
import 'package:barber_flow/features/barber/presentation/pages/manage_team_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeBarberRepository implements BarberRepository {
  BarberProfileEntity stored;

  _FakeBarberRepository(this.stored);

  @override
  FutureEither<BarberProfileEntity?> getMyBarberShop(String ownerId) async =>
      Right(stored);

  @override
  Stream<BarberProfileEntity?> watchMyBarberShop(String ownerId) =>
      const Stream.empty();

  @override
  FutureEither<BarberProfileEntity> saveBarberShop(
    BarberProfileEntity profile,
  ) async {
    stored = profile;
    return Right(profile);
  }

  @override
  FutureEither<BarberProfileEntity> toggleShopOpenStatus({
    required String ownerId,
    required bool isOpen,
  }) async {
    stored = stored.copyWith(isOpen: isOpen);
    return Right(stored);
  }
}

BarberProfileEntity _initialProfile({bool isSoloBarber = true}) {
  return BarberProfileEntity(
    id: 'shop-1',
    ownerId: 'shop-1',
    name: 'Barbearia Dom Bigode',
    isSoloBarber: isSoloBarber,
    onboardingCompleted: true,
    workingHours: DayWorkingHours.defaultSchedule(),
  );
}

void main() {
  testWidgets('ManageServicesPage creates a service and persists it', (
    tester,
  ) async {
    final repo = _FakeBarberRepository(_initialProfile());
    final bloc = BarberShopBloc(
      GetMyBarberShop(repo),
      SaveBarberShop(repo),
      ToggleShopOpenStatus(repo),
    )..add(const LoadMyBarberShopEvent('shop-1'));
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: bloc,
          child: const ManageServicesPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nenhum serviço cadastrado'), findsOneWidget);

    await tester.tap(find.text('Novo Serviço'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Corte Social');
    await tester.enterText(fields.at(1), '45,00');

    final submit = find.text('Adicionar Serviço');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(repo.stored.services.length, 1);
    expect(repo.stored.services.first.name, 'Corte Social');
    expect(repo.stored.services.first.price, 45.0);
    expect(find.text('Corte Social'), findsOneWidget);
  });

  testWidgets('ManageTeamPage switches from solo mode and adds a team member', (
    tester,
  ) async {
    final repo = _FakeBarberRepository(_initialProfile(isSoloBarber: true));
    final bloc = BarberShopBloc(
      GetMyBarberShop(repo),
      SaveBarberShop(repo),
      ToggleShopOpenStatus(repo),
    )..add(const LoadMyBarberShopEvent('shop-1'));
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: bloc,
          child: const ManageTeamPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Modo Barbeiro Autônomo'), findsOneWidget);

    await tester.tap(find.text('Ativar modo Com Equipe'));
    await tester.pumpAndSettle();

    expect(repo.stored.isSoloBarber, isFalse);
    expect(find.text('Nenhum profissional cadastrado'), findsOneWidget);

    await tester.tap(find.text('Adicionar Profissional'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Lucas Rocha');
    await tester.enterText(fields.at(1), 'Barbeiro Sênior');

    final submit = find.text('Adicionar Profissional').last;
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(repo.stored.team.length, 1);
    expect(repo.stored.team.first.name, 'Lucas Rocha');
    expect(find.text('Lucas Rocha'), findsOneWidget);
  });
}
