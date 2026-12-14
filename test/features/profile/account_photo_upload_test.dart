import 'package:barber_flow/core/services/image_upload_service.dart';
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
import 'package:barber_flow/features/profile/presentation/pages/account_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:image_picker/image_picker.dart';

class _FakeAuthRepository implements AuthRepository {
  UserEntity currentUser;
  String? updatedPhotoUrl;

  _FakeAuthRepository(this.currentUser);

  @override
  FutureEither<UserEntity?> getCurrentUser() async => Right(currentUser);

  @override
  FutureEither<UserEntity> updateProfile({
    String? name,
    String? photoUrl,
  }) async {
    updatedPhotoUrl = photoUrl;
    currentUser = UserEntity(
      uid: currentUser.uid,
      name: name ?? currentUser.name,
      email: currentUser.email,
      phoneNumber: currentUser.phoneNumber,
      photoUrl: photoUrl ?? currentUser.photoUrl,
      role: currentUser.role,
    );
    return Right(currentUser);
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
  test('ImageUploadService.buildStoragePath uses users root for profile photos', () {
    final path = ImageUploadService.buildStoragePath(
      ownerId: 'uid-123',
      rootFolder: 'users',
      folder: 'profile',
      timestampMs: 999,
    );
    expect(path, 'users/uid-123/profile/img_999.jpg');
  });

  testWidgets('AccountPage camera button picks photo and updates user profile', (
    tester,
  ) async {
    const initialUser = UserEntity(
      uid: 'uid-123',
      name: 'Leonardo',
      email: 'leo@example.com',
      phoneNumber: '+5511999999999',
      role: 'client',
    );
    final repo = _FakeAuthRepository(initialUser);
    final authBloc = _createTestAuthBloc(repo);
    addTearDown(authBloc.close);

    // Seed authenticated state
    authBloc.emit(const AuthSuccess(initialUser));

    ImageSource? pickedSource;

    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: MaterialApp(
          home: AccountPage(
            onUploadPhoto: (source) async {
              pickedSource = source;
              return 'https://example.com/new-avatar.jpg';
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap camera icon on avatar
    await tester.tap(find.byIcon(Icons.camera_alt));
    await tester.pumpAndSettle();

    expect(find.text('Alterar foto de perfil'), findsOneWidget);
    expect(find.text('Escolher da galeria'), findsOneWidget);
    expect(find.text('Tirar foto com a câmera'), findsOneWidget);

    // Choose gallery option
    await tester.tap(find.text('Escolher da galeria'));
    await tester.pumpAndSettle();

    expect(pickedSource, ImageSource.gallery);
    expect(repo.updatedPhotoUrl, 'https://example.com/new-avatar.jpg');
    expect(authBloc.state, isA<AuthProfileUpdated>());
    expect(
      (authBloc.state as AuthProfileUpdated).user.photoUrl,
      'https://example.com/new-avatar.jpg',
    );
    expect(
      find.text('Foto de perfil atualizada com sucesso!'),
      findsOneWidget,
    );
  });
}
