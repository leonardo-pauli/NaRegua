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
import 'package:barber_flow/features/auth/presentation/pages/register_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeAuthRepository implements AuthRepository {
  String? lastRegisteredRole;

  @override
  FutureEither<UserEntity> signUpWithEmail(
    String name,
    String email,
    String password, {
    String? phoneNumber,
    String role = 'client',
  }) async {
    lastRegisteredRole = role;
    return Right(
      UserEntity(
        uid: 'u1',
        name: name,
        email: email,
        phoneNumber: phoneNumber,
        role: role,
      ),
    );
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
  );
}

void main() {
  testWidgets('RegisterPage sends selected barber role on submit', (
    tester,
  ) async {
    final repo = _FakeAuthRepository();
    final bloc = _createTestAuthBloc(repo);
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: bloc,
          child: const RegisterPage(),
        ),
      ),
    );

    expect(find.text('Sou Cliente'), findsOneWidget);
    expect(find.text('Sou Barbeiro'), findsOneWidget);

    await tester.tap(find.text('Sou Barbeiro'));
    await tester.pumpAndSettle();

    expect(find.text('Conta de Barbeiro ✂️'), findsOneWidget);

    final textFields = find.byType(TextFormField);
    await tester.enterText(textFields.at(0), 'Carlos Silva');
    await tester.enterText(textFields.at(1), 'carlos@barber.com');
    await tester.enterText(textFields.at(2), '11988887777');
    await tester.enterText(textFields.at(3), '123456');

    final submitButton = find.text('Cadastrar');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(repo.lastRegisteredRole, 'barber');
  });
}
