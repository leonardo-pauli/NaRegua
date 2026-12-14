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
import 'package:barber_flow/features/auth/presentation/bloc/auth_state.dart';
import 'package:barber_flow/features/home/domain/entities/barber_review.dart';
import 'package:barber_flow/features/home/domain/entities/barber_shop.dart';
import 'package:barber_flow/features/home/presentation/pages/barber_detail_page.dart';
import 'package:barber_flow/features/home/presentation/widgets/barber_review_tab.dart';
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

AuthBloc _buildAuthBloc() {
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
    id: 'shop-1',
    name: 'Zé Ruela BarberShop',
    subtitle: 'Corte & Barba',
    imageUrl: '',
    address: 'Rua Central, 100',
    distance: '1.0 km',
    rating: 4.5,
    reviewsCount: 1,
    isOpen: true,
    isSoloBarber: true,
    aboutText: 'Corte moderno e atendimento pontual.',
    weekdayHours: '09:00 - 19:00',
    weekendHours: '09:00 - 17:00',
    team: [],
    services: [],
    reviews: [
      BarberReview(
        id: 'rev-1',
        authorName: 'Carlos Silva',
        rating: 4.5,
        comment: 'Excelente corte e ambiente muito limpo!',
        authorImageUrl: '',
        barberReply: 'Muito obrigado, Carlos! Te esperamos na próxima.',
        replies: [
          BarberReviewReply(
            id: 'rep-1',
            authorId: 'client-2',
            authorName: 'João Pedro',
            text: 'Concordo, melhor degradê da região!',
            isShopOwner: false,
          ),
        ],
      ),
    ],
    availableTimeSlots: ['09:00', '10:00'],
  );
}

void main() {
  testWidgets('BarberDetailPage shows only 3 tabs and renders Avaliações inside Sobre', (
    tester,
  ) async {
    final shop = _sampleShop();

    await tester.pumpWidget(
      MaterialApp(
        home: BarberDetailPage(barberShop: shop),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sobre'), findsOneWidget);
    expect(find.text('Serviços'), findsOneWidget);
    expect(find.text('Horários'), findsOneWidget);
    // Avaliações is now a section inside Sobre, not a tab icon with star_outline
    expect(find.byIcon(Icons.star_outline), findsNothing);
    expect(find.text('Avaliações'), findsOneWidget);
    expect(find.text('Carlos Silva'), findsOneWidget);
    expect(
      find.text('Muito obrigado, Carlos! Te esperamos na próxima.'),
      findsOneWidget,
    );
    expect(find.text('Concordo, melhor degradê da região!'), findsOneWidget);
    expect(find.byIcon(Icons.subdirectory_arrow_right_rounded), findsNWidgets(2));
  });

  testWidgets('BarberReviewTab allows authenticated user to submit a reply', (
    tester,
  ) async {
    final authBloc = _buildAuthBloc();
    addTearDown(authBloc.close);
    authBloc.emit(
      const AuthSuccess(
        UserEntity(
          uid: 'user-99',
          name: 'Maria Clara',
          email: 'maria@example.com',
          role: 'client',
        ),
      ),
    );

    String? submittedText;
    String? submittedReviewId;
    bool? submittedIsOwner;

    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: BarberReviewTab(
                barberShop: _sampleShop(),
                onSubmitReply: ({
                  required barberShopId,
                  required reviewId,
                  required authorId,
                  required authorName,
                  required authorImageUrl,
                  required text,
                  required isShopOwner,
                }) async {
                  submittedReviewId = reviewId;
                  submittedText = text;
                  submittedIsOwner = isShopOwner;
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Responder'));
    await tester.pumpAndSettle();

    expect(find.text('Responder a Carlos Silva'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Também recomendo demais!');
    await tester.tap(find.text('Enviar resposta'));
    await tester.pumpAndSettle();

    expect(submittedReviewId, 'rev-1');
    expect(submittedText, 'Também recomendo demais!');
    expect(submittedIsOwner, isFalse);
  });
}
