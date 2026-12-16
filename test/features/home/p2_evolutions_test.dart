import 'dart:async';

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
import 'package:barber_flow/features/barber/data/models/barber_profile_model.dart';
import 'package:barber_flow/features/barber/domain/entities/barber_profile_entity.dart';
import 'package:barber_flow/features/barber/domain/entities/working_hours_entity.dart';
import 'package:barber_flow/features/barber/domain/repositories/barber_repository.dart';
import 'package:barber_flow/features/barber/domain/usecases/get_my_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/save_barber_shop.dart';
import 'package:barber_flow/features/barber/domain/usecases/toggle_shop_open_status.dart';
import 'package:barber_flow/features/barber/domain/usecases/watch_my_barber_shop.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_bloc.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_event.dart';
import 'package:barber_flow/features/barber/presentation/bloc/barber_shop_state.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:barber_flow/features/booking/presentation/state/booking_state.dart';
import 'package:barber_flow/features/home/data/models/barber_shop_model.dart';
import 'package:barber_flow/features/home/domain/entities/barber_filter.dart';
import 'package:barber_flow/features/home/domain/entities/barber_service.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_about_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _StreamingBarberRepo implements BarberRepository {
  BarberProfileEntity? initial;
  final controller = StreamController<BarberProfileEntity?>.broadcast();

  _StreamingBarberRepo(this.initial);

  @override
  FutureEither<BarberProfileEntity?> getMyBarberShop(String ownerId) async =>
      Right(initial);

  @override
  Stream<BarberProfileEntity?> watchMyBarberShop(String ownerId) =>
      controller.stream;

  @override
  FutureEither<BarberProfileEntity> saveBarberShop(
    BarberProfileEntity profile,
  ) async => Right(profile);

  @override
  FutureEither<BarberProfileEntity> toggleShopOpenStatus({
    required String ownerId,
    required bool isOpen,
  }) async => Right(initial!.copyWith(isOpen: isOpen));

  void dispose() => controller.close();
}

class _FakeAuthRepo implements AuthRepository {
  @override
  FutureEither<UserEntity?> getCurrentUser() async => const Right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AuthBloc _createTestAuthBloc() {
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

BarberShop _shop({
  required String id,
  required String name,
  required double distanceKm,
  required double rating,
  required bool isOpen,
  int reviewsCount = 10,
  List<String> portfolioImages = const [],
}) {
  return BarberShop(
    id: id,
    name: name,
    subtitle: 'Corte & Barba',
    address: 'Rua Teste, 10',
    distance: '${distanceKm.toStringAsFixed(1)} km',
    distanceKm: distanceKm,
    rating: rating,
    reviewsCount: reviewsCount,
    imageUrl: '',
    isOpen: isOpen,
    aboutText: 'Descrição da barbearia',
    weekdayHours: '09:00 - 19:00',
    weekendHours: '09:00 - 15:00',
    isSoloBarber: true,
    availableTimeSlots: const ['09:00'],
    team: const [],
    services: const [
      BarberService(
        id: 's1',
        name: 'Corte',
        description: '',
        imageUrl: '',
        price: 45,
        durationMinutes: 30,
      ),
    ],
    reviews: const [],
    portfolioImages: portfolioImages,
  );
}

void main() {
  tearDown(() => bookingStore.clear());

  group('P2.1 — Barbershop portfolio gallery', () {
    test('BarberProfileModel and BarberShopModel round-trip portfolioImages (max 6)', () {
      final images = List.generate(8, (i) => 'https://example.com/cut_$i.jpg');
      final profile = BarberProfileModel(
        id: 'shop-1',
        ownerId: 'shop-1',
        name: 'Dom Bigode',
        workingHours: DayWorkingHours.defaultSchedule(),
        onboardingCompleted: true,
        portfolioImages: images,
      );

      final map = profile.toMap();
      final reparsedProfile = BarberProfileModel.fromMap(map, documentId: 'shop-1');
      final mappedShop = BarberShopModel.fromFirestoreMap(map, documentId: 'shop-1');

      expect(reparsedProfile.portfolioImages.length, 6);
      expect(mappedShop.portfolioImages.length, 6);
      expect(mappedShop.portfolioImages.first, 'https://example.com/cut_0.jpg');
    });

    testWidgets('BarberAboutTab renders Portfólio de Cortes grid when present', (
      tester,
    ) async {
      final shop = _shop(
        id: 'shop-port',
        name: 'Barbearia Top',
        distanceKm: 1.0,
        rating: 4.9,
        isOpen: true,
        portfolioImages: const ['data:image/jpeg;base64,', 'data:image/jpeg;base64,'],
      );
      final authBloc = _createTestAuthBloc();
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

      expect(find.text('Portfólio de Cortes'), findsOneWidget);
      expect(find.byType(GridView), findsOneWidget);
    });
  });

  group('P2.2 — Explicit sorting in filterBarberShops', () {
    final shops = [
      _shop(id: 'a', name: 'Longe 5★ Fechada', distanceKm: 5.0, rating: 5.0, isOpen: false),
      _shop(id: 'b', name: 'Perto 4.2★ Aberta', distanceKm: 0.8, rating: 4.2, isOpen: true),
      _shop(id: 'c', name: 'Média 4.8★ Aberta', distanceKm: 2.0, rating: 4.8, isOpen: true),
    ];

    test('sorts by nearest distance', () {
      final res = filterBarberShops(
        shops,
        criteria: const BarberFilterCriteria(sortBy: BarberSortOption.nearest),
      );
      expect(res.map((s) => s.id).toList(), ['b', 'c', 'a']);
    });

    test('sorts by highest rating', () {
      final res = filterBarberShops(
        shops,
        criteria: const BarberFilterCriteria(
          sortBy: BarberSortOption.highestRated,
        ),
      );
      expect(res.map((s) => s.id).toList(), ['a', 'c', 'b']);
    });

    test('sorts open barbershops first', () {
      final res = filterBarberShops(
        shops,
        criteria: const BarberFilterCriteria(sortBy: BarberSortOption.openFirst),
      );
      expect(res.map((s) => s.id).toList(), ['b', 'c', 'a']);
    });
  });

  group('P2.3 — BarberShopBloc real-time snapshots stream', () {
    test('updates BarberShopLoaded automatically when stream emits new rating', () async {
      final initial = BarberProfileEntity(
        id: 'owner-1',
        ownerId: 'owner-1',
        name: 'Dom Bigode',
        onboardingCompleted: true,
        workingHours: DayWorkingHours.defaultSchedule(),
        rating: 4.5,
        reviewsCount: 2,
      );
      final repo = _StreamingBarberRepo(initial);
      final bloc = BarberShopBloc(
        GetMyBarberShop(repo),
        SaveBarberShop(repo),
        ToggleShopOpenStatus(repo),
        WatchMyBarberShop(repo),
      );
      addTearDown(() async {
        await bloc.close();
        repo.dispose();
      });

      bloc.add(const LoadMyBarberShopEvent('owner-1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state, isA<BarberShopLoaded>());
      expect((bloc.state as BarberShopLoaded).profile.reviewsCount, 2);

      // Push live Firestore snapshot update (new review arrived!)
      repo.controller.add(initial.copyWith(rating: 4.7, reviewsCount: 3));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state, isA<BarberShopLoaded>());
      expect((bloc.state as BarberShopLoaded).profile.rating, 4.7);
      expect((bloc.state as BarberShopLoaded).profile.reviewsCount, 3);
    });
  });

  group('P2.4 — Immutable BookingEntity & BookingStore', () {
    test('copyWith does not mutate original and BookingStore replaces immutably', () {
      final shop = _shop(
        id: 'shop-imm',
        name: 'Imutável Barber',
        distanceKm: 1.0,
        rating: 5.0,
        isOpen: true,
      );
      final original = BookingEntity(
        id: 'bk-1',
        barberShop: shop,
        selectedServices: shop.services,
        selectedDate: DateTime(2026, 12, 20),
        selectedTime: '10:00',
        status: BookingStatus.confirmed,
      );

      expect(
        () => original.selectedServices.add(shop.services.first),
        throwsUnsupportedError,
      );

      final copied = original.copyWith(
        selectedTime: '14:00',
        status: BookingStatus.cancelled,
      );
      expect(original.selectedTime, '10:00');
      expect(original.status, BookingStatus.confirmed);
      expect(copied.selectedTime, '14:00');
      expect(copied.status, BookingStatus.cancelled);

      bookingStore.addBooking(original);
      bookingStore.rescheduleBooking(
        bookingId: 'bk-1',
        newDate: DateTime(2026, 12, 21),
        newTime: '15:30',
      );
      expect(bookingStore.value.first.selectedTime, '15:30');
      expect(original.selectedTime, '10:00');

      bookingStore.cancelBooking('bk-1');
      expect(bookingStore.value.first.status, BookingStatus.cancelled);
      expect(original.status, BookingStatus.confirmed);
    });
  });
}
