import 'package:barber_flow/core/error/failures.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/barber_repository.dart';
import 'package:barber_flow/features/barber/domain/usecases/get_my_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/save_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/toggle_shop_open_status.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeBarberRepository implements BarberRepository {
  BarberProfileEntity? storedShop;
  Failure? failureToReturn;

  @override
  FutureEither<BarberProfileEntity?> getMyBarberShop(String ownerId) async {
    if (failureToReturn != null) return Left(failureToReturn!);
    return Right(storedShop);
  }

  @override
  Stream<BarberProfileEntity?> watchMyBarberShop(String ownerId) =>
      const Stream.empty();

  @override
  FutureEither<BarberProfileEntity> saveBarberShop(
    BarberProfileEntity profile,
  ) async {
    if (failureToReturn != null) return Left(failureToReturn!);
    storedShop = profile;
    return Right(profile);
  }

  @override
  FutureEither<BarberProfileEntity> toggleShopOpenStatus({
    required String ownerId,
    required bool isOpen,
  }) async {
    if (failureToReturn != null) return Left(failureToReturn!);
    storedShop = storedShop!.copyWith(isOpen: isOpen);
    return Right(storedShop!);
  }
}

BarberProfileEntity _sampleProfile({
  bool onboardingCompleted = true,
  bool isOpen = true,
}) {
  return BarberProfileEntity(
    id: 'b1',
    ownerId: 'b1',
    name: 'Barbearia Central',
    phoneNumber: '+5511999999999',
    address: 'Rua 1, 10',
    city: 'São Paulo',
    onboardingCompleted: onboardingCompleted,
    isOpen: isOpen,
    workingHours: DayWorkingHours.defaultSchedule(),
  );
}

void main() {
  late _FakeBarberRepository repository;
  late BarberShopBloc bloc;

  setUp(() {
    repository = _FakeBarberRepository();
    bloc = BarberShopBloc(
      GetMyBarberShop(repository),
      SaveBarberShop(repository),
      ToggleShopOpenStatus(repository),
    );
  });

  tearDown(() => bloc.close());

  test('emits BarberShopNeedsOnboarding when shop does not exist', () async {
    repository.storedShop = null;

    final future = expectLater(
      bloc.stream,
      emitsInOrder([
        const BarberShopLoading(),
        const BarberShopNeedsOnboarding(),
      ]),
    );

    bloc.add(const LoadMyBarberShopEvent('b1'));
    await future;
  });

  test('emits BarberShopLoaded when completed shop exists', () async {
    final shop = _sampleProfile();
    repository.storedShop = shop;

    final future = expectLater(
      bloc.stream,
      emitsInOrder([
        const BarberShopLoading(),
        BarberShopLoaded(shop),
      ]),
    );

    bloc.add(const LoadMyBarberShopEvent('b1'));
    await future;
  });

  test('emits BarberShopError on Firestore read failure', () async {
    repository.failureToReturn = const ServerFailure('Sem conexão');

    final future = expectLater(
      bloc.stream,
      emitsInOrder([
        const BarberShopLoading(),
        const BarberShopError('Sem conexão'),
      ]),
    );

    bloc.add(const LoadMyBarberShopEvent('b1'));
    await future;
  });

  test('saves onboarding and transitions to BarberShopLoaded', () async {
    final shop = _sampleProfile();

    final future = expectLater(
      bloc.stream,
      emitsInOrder([
        const BarberShopNeedsOnboarding(isSaving: true),
        BarberShopLoaded(shop, actionSuccessMessage: 'Barbearia salva com sucesso!'),
      ]),
    );

    bloc.add(SaveBarberShopEvent(shop));
    await future;
  });

  test('toggles shop open status and resets on logout', () async {
    final shop = _sampleProfile(isOpen: true);
    repository.storedShop = shop;

    bloc.add(const LoadMyBarberShopEvent('b1'));
    await expectLater(bloc.stream, emitsThrough(BarberShopLoaded(shop)));

    bloc.add(const ToggleShopOpenStatusEvent(ownerId: 'b1', isOpen: false));
    await expectLater(
      bloc.stream,
      emitsInOrder([
        BarberShopLoaded(shop, isTogglingStatus: true),
        BarberShopLoaded(
          shop.copyWith(isOpen: false),
          actionSuccessMessage: 'Barbearia fechada no momento',
        ),
      ]),
    );

    bloc.add(const ResetBarberShopEvent());
    await expectLater(bloc.stream, emits(const BarberShopInitial()));
  });
}
