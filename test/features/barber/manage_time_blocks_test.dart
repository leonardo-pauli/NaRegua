import 'package:barber_flow/core/theme/app_theme.dart';
import 'package:barber_flow/core/utils/typedefs.dart';
import 'package:barber_flow/features/barber/data/models/barber_profile_model.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/time_block_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/barber_repository.dart';
import 'package:barber_flow/features/barber/domain/usecases/get_my_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/save_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/toggle_shop_open_status.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/pages/manage_time_blocks_page.dart';
import 'package:barber_flow/features/booking/domain/utils/slot_availability.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeBarberRepository implements BarberRepository {
  BarberProfileEntity? stored;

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
  }) async => Right(stored!);
}

void main() {
  final targetDate = DateTime(2027, 2, 10);
  const slots = ['09:00', '09:30', '10:00', '14:00', '14:30', '15:00', '16:00'];

  group('TimeBlockEntity & SlotAvailability', () {
    test('round-trips timeBlocks through BarberProfileModel toMap/fromMap', () {
      final profile = BarberProfileEntity(
        id: 'shop-1',
        ownerId: 'owner-1',
        name: 'Dom Bigode',
        onboardingCompleted: true,
        workingHours: DayWorkingHours.defaultSchedule(),
        timeBlocks: [
          TimeBlockEntity(
            id: 'b1',
            date: targetDate,
            isFullDay: false,
            startTime: '14:00',
            endTime: '16:00',
            professionalName: 'Lucas',
            reason: 'Dentista',
          ),
        ],
      );

      final map = BarberProfileModel.fromEntity(profile).toMap();
      final decoded = BarberProfileModel.fromMap(map);

      expect(decoded.timeBlocks.length, 1);
      expect(decoded.timeBlocks.first.id, 'b1');
      expect(decoded.timeBlocks.first.isFullDay, isFalse);
      expect(decoded.timeBlocks.first.startTime, '14:00');
      expect(decoded.timeBlocks.first.endTime, '16:00');
      expect(decoded.timeBlocks.first.professionalName, 'Lucas');
      expect(decoded.timeBlocks.first.reason, 'Dentista');
    });

    test('blocks full day and partial time ranges correctly', () {
      final fullDayUnavailable = SlotAvailability.getUnavailableSlots(
        allSlots: slots,
        selectedDate: targetDate,
        requestedDurationMinutes: 30,
        appointments: const [],
        timeBlocks: [
          TimeBlockEntity(id: 'b1', date: targetDate, isFullDay: true),
        ],
        isSoloBarber: true,
      );
      expect(fullDayUnavailable, equals(slots.toSet()));

      final partialUnavailable = SlotAvailability.getUnavailableSlots(
        allSlots: slots,
        selectedDate: targetDate,
        requestedDurationMinutes: 30,
        appointments: const [],
        timeBlocks: [
          TimeBlockEntity(
            id: 'b2',
            date: targetDate,
            isFullDay: false,
            startTime: '14:00',
            endTime: '15:30',
          ),
        ],
        isSoloBarber: true,
      );
      expect(partialUnavailable, equals({'14:00', '14:30', '15:00'}));
    });

    test('applies professional-specific blocks only to that professional', () {
      final blocks = [
        TimeBlockEntity(
          id: 'b1',
          date: targetDate,
          isFullDay: true,
          professionalName: 'Lucas',
        ),
      ];

      final forLucas = SlotAvailability.getUnavailableSlots(
        allSlots: slots,
        selectedDate: targetDate,
        requestedDurationMinutes: 30,
        appointments: const [],
        timeBlocks: blocks,
        isSoloBarber: false,
        selectedProfessionalName: 'Lucas',
        teamMemberNames: const ['Lucas', 'Gabriel'],
      );
      expect(forLucas, equals(slots.toSet()));

      final forGabriel = SlotAvailability.getUnavailableSlots(
        allSlots: slots,
        selectedDate: targetDate,
        requestedDurationMinutes: 30,
        appointments: const [],
        timeBlocks: blocks,
        isSoloBarber: false,
        selectedProfessionalName: 'Gabriel',
        teamMemberNames: const ['Lucas', 'Gabriel'],
      );
      expect(forGabriel, isEmpty);
    });
  });

  testWidgets('ManageTimeBlocksPage creates and persists a new time block', (
    tester,
  ) async {
    final initialProfile = BarberProfileEntity(
      id: 'shop-1',
      ownerId: 'owner-1',
      name: 'Dom Bigode',
      onboardingCompleted: true,
      workingHours: DayWorkingHours.defaultSchedule(),
    );
    final repo = _FakeBarberRepository(initialProfile);
    final bloc = BarberShopBloc(
      GetMyBarberShop(repo),
      SaveBarberShop(repo),
      ToggleShopOpenStatus(repo),
    )..add(const LoadMyBarberShopEvent('owner-1'));
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BlocProvider.value(
          value: bloc,
          child: const ManageTimeBlocksPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma folga ou bloqueio cadastrado'), findsOneWidget);

    await tester.tap(find.text('Novo bloqueio'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ex: Feriado, consulta médica, folga...'),
      'Feriado Municipal',
    );
    await tester.ensureVisible(find.text('Salvar Bloqueio'));
    await tester.tap(find.text('Salvar Bloqueio'));
    await tester.pumpAndSettle();

    expect(repo.stored!.timeBlocks.length, 1);
    expect(repo.stored!.timeBlocks.first.reason, 'Feriado Municipal');
    expect(repo.stored!.timeBlocks.first.isFullDay, isTrue);
    expect(find.text('Feriado Municipal'), findsOneWidget);
  });
}
