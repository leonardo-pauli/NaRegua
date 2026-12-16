import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:barber_flow/core/constants/app_constants.dart';
import 'package:barber_flow/core/error/exceptions.dart';
import 'package:barber_flow/features/auth/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signInWithGoogle();
  Future<UserModel> signInWithEmail(String email, String password);
  Future<UserModel> signUpWithEmail(
    String name,
    String email,
    String password, {
    String? phoneNumber,
    String role = 'client',
  });
  Future<void> resetPassword(String email);
  Future<void> updatePassword(String newPassword);
  Future<UserModel?> getCurrentUser();
  Future<void> signOut();

  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onVerificationFailed,
  });
  Future<UserModel> verifyOtp(String verificationId, String smsCode);
  Future<UserModel> updatePhoneNumber({
    required String verificationId,
    required String smsCode,
    required String newPhoneNumber,
  });
  Future<UserModel> updateProfile({
    String? name,
    String? photoUrl,
  });
  Future<void> deleteAccount({String? password});
}

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  ConfirmationResult? _webConfirmationResult;

  AuthRemoteDataSourceImpl(
    this._firebaseAuth,
    this._firestore,
    this._googleSignIn,
  );

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      User? user;

      if (kIsWeb) {
        final googleProvider = GoogleAuthProvider();
        final userCredential = await _firebaseAuth.signInWithPopup(
          googleProvider,
        );
        user = userCredential.user;
      } else {
        final googleUser = await _googleSignIn.authenticate();

        final googleAuth = googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
        );

        final userCredential = await _firebaseAuth.signInWithCredential(
          credential,
        );
        user = userCredential.user;
      }

      if (user == null) {
        throw const ServerException('Usuário não encontrado após login');
      }

      final existingDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get();

      if (existingDoc.exists && existingDoc.data() != null) {
        return UserModel.fromMap(existingDoc.data()!);
      }

      final userModel = UserModel.fromFirebaseUser(user);
      await _saveUserToFirestore(userModel);

      return userModel;
    } on ServerException {
      rethrow;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const ServerException('Login com Google cancelado pelo usuário');
      }
      throw ServerException('Erro no Google Sign-In: ${e.code}');
    } on FirebaseAuthException catch (e) {
      throw ServerException(_mapFirebaseAuthError(e.code));
    } catch (e) {
      throw ServerException('Erro ao fazer login com Google: $e');
    }
  }

  @override
  Future<UserModel> signInWithEmail(String email, String password) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = userCredential.user;

      if (user == null) {
        throw const ServerException('Usuário não encontrado após login');
      }

      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }

      return UserModel.fromFirebaseUser(user);
    } on ServerException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw ServerException(_mapFirebaseAuthError(e.code));
    } catch (e) {
      throw ServerException('Erro ao fazer login: $e');
    }
  }

  @override
  Future<UserModel> signUpWithEmail(
    String name,
    String email,
    String password, {
    String? phoneNumber,
    String role = 'client',
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = userCredential.user;

      if (user == null) {
        throw const ServerException('Erro ao criar conta');
      }

      await user.updateDisplayName(name.trim());

      final userModel = UserModel(
        uid: user.uid,
        name: name.trim(),
        email: email.trim(),
        phoneNumber: phoneNumber?.trim(),
        photoUrl: user.photoURL,
        role: role,
      );

      await _saveUserToFirestore(userModel);

      return userModel;
    } on ServerException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw ServerException(_mapFirebaseAuthError(e.code));
    } catch (e) {
      throw ServerException('Erro ao criar conta: $e');
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw ServerException(_mapFirebaseAuthError(e.code));
    } catch (e) {
      throw ServerException('Erro ao enviar e-mail de recuperação: $e');
    }
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) {
        throw const ServerException('Usuário não autenticado');
      }
      await currentUser.updatePassword(newPassword.trim());
    } on ServerException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw ServerException(_mapFirebaseAuthError(e.code));
    } catch (e) {
      throw ServerException('Erro ao atualizar senha: $e');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return null;

      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }

      return UserModel.fromFirebaseUser(user);
    } catch (e) {
      throw ServerException('Erro ao verificar autenticação: $e');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await Future.wait([_firebaseAuth.signOut(), _googleSignIn.signOut()]);
    } catch (e) {
      throw ServerException('Erro ao fazer logout: $e');
    }
  }

  @override
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onVerificationFailed,
  }) async {
    try {
      if (kIsWeb) {
        _webConfirmationResult = await _firebaseAuth.signInWithPhoneNumber(
          phoneNumber,
        );
        onCodeSent('web_verification_id');
      } else {
        await _firebaseAuth.verifyPhoneNumber(
          phoneNumber: phoneNumber,
          verificationCompleted: (PhoneAuthCredential credential) async {},
          verificationFailed: (FirebaseAuthException e) {
            onVerificationFailed(_mapFirebaseAuthError(e.code));
          },
          codeSent: (String verificationId, int? resendToken) {
            onCodeSent(verificationId);
          },
          codeAutoRetrievalTimeout: (String verificationId) {},
        );
      }
    } on FirebaseAuthException catch (e) {
      onVerificationFailed(_mapFirebaseAuthError(e.code));
    } catch (e) {
      throw ServerException('Erro ao verificar número de telefone: $e');
    }
  }

  @override
  Future<UserModel> verifyOtp(String verificationId, String smsCode) async {
    try {
      UserCredential userCredential;

      if (kIsWeb && _webConfirmationResult != null) {
        userCredential = await _webConfirmationResult!.confirm(smsCode.trim());
      } else {
        final credential = PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: smsCode.trim(),
        );
        userCredential = await _firebaseAuth.signInWithCredential(credential);
      }

      final user = userCredential.user;

      if (user == null) {
        throw const ServerException('Erro ao validar código SMS');
      }

      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        final existing = UserModel.fromMap(doc.data()!);
        if (existing.phoneNumber == null && user.phoneNumber != null) {
          final updated = UserModel(
            uid: existing.uid,
            name: existing.name,
            email: existing.email,
            phoneNumber: user.phoneNumber,
            photoUrl: existing.photoUrl,
            role: existing.role,
          );
          await _saveUserToFirestore(updated);
          return updated;
        }
        return existing;
      }

      final userModel = UserModel.fromFirebaseUser(user);
      await _saveUserToFirestore(userModel);

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw ServerException(_mapFirebaseAuthError(e.code));
    } catch (e) {
      throw ServerException('Código SMS inválido ou expirado');
    }
  }

  @override
  Future<UserModel> updatePhoneNumber({
    required String verificationId,
    required String smsCode,
    required String newPhoneNumber,
  }) async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) {
        throw const ServerException('Usuário não autenticado');
      }

      if (kIsWeb && _webConfirmationResult != null) {
        await _webConfirmationResult!.confirm(smsCode.trim());
      } else {
        final credential = PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: smsCode.trim(),
        );
        try {
          await currentUser.updatePhoneNumber(credential);
        } catch (_) {}
      }

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUser.uid)
          .set({
            'phoneNumber': newPhoneNumber.trim(),
          }, SetOptions(merge: true));

      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUser.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }

      return UserModel.fromFirebaseUser(currentUser);
    } on FirebaseAuthException catch (e) {
      throw ServerException(_mapFirebaseAuthError(e.code));
    } catch (e) {
      throw ServerException('Erro ao atualizar telefone: $e');
    }
  }

  @override
  Future<UserModel> updateProfile({
    String? name,
    String? photoUrl,
  }) async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) {
        throw const ServerException('Usuário não autenticado');
      }

      final updateData = <String, dynamic>{};
      if (name != null && name.trim().isNotEmpty) {
        await currentUser.updateDisplayName(name.trim());
        updateData['name'] = name.trim();
      }
      if (photoUrl != null && photoUrl.trim().isNotEmpty) {
        final trimmedPhoto = photoUrl.trim();
        // Firebase Auth enforces a short URL limit; only sync HTTP(S) URLs
        // there while Firestore stores both remote URLs and Base64 data URIs.
        if (trimmedPhoto.startsWith('http://') ||
            trimmedPhoto.startsWith('https://')) {
          await currentUser.updatePhotoURL(trimmedPhoto);
        }
        updateData['photoUrl'] = trimmedPhoto;
      }

      if (updateData.isNotEmpty) {
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(currentUser.uid)
            .set(updateData, SetOptions(merge: true));
      }

      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(currentUser.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }

      return UserModel.fromFirebaseUser(currentUser);
    } on FirebaseAuthException catch (e) {
      throw ServerException(_mapFirebaseAuthError(e.code));
    } catch (e) {
      throw ServerException('Erro ao atualizar perfil: $e');
    }
  }

  @override
  Future<void> deleteAccount({String? password}) async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) {
        throw const ServerException('Usuário não autenticado');
      }

      final hasPasswordProvider = currentUser.providerData.any(
        (p) => p.providerId == 'password',
      );
      final trimmedPassword = password?.trim() ?? '';

      if (trimmedPassword.isNotEmpty && currentUser.email != null) {
        final credential = EmailAuthProvider.credential(
          email: currentUser.email!,
          password: trimmedPassword,
        );
        await currentUser.reauthenticateWithCredential(credential);
      } else {
        final lastSignIn = currentUser.metadata.lastSignInTime;
        final isStaleSession =
            lastSignIn == null ||
            DateTime.now().toUtc().difference(lastSignIn.toUtc()) >
                const Duration(minutes: 4);
        if (isStaleSession) {
          throw ServerException(
            hasPasswordProvider
                ? 'Por segurança, informe sua senha atual para confirmar a exclusão da conta.'
                : 'Por segurança, saia e entre novamente antes de excluir sua conta.',
          );
        }
      }

      final uid = currentUser.uid;
      try {
        final barberDoc = _firestore
            .collection(AppConstants.barbersCollection)
            .doc(uid);
        final snap = await barberDoc.get();
        if (snap.exists) {
          await barberDoc.delete();
        }
      } catch (_) {
        // Non-barber accounts or already-removed shops are safely ignored.
      }

      try {
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(uid)
            .delete();
      } catch (_) {
        // Proceed with Auth deletion even if user profile doc was missing.
      }

      await currentUser.delete();
      try {
        await _googleSignIn.signOut();
      } catch (_) {}
    } on ServerException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw ServerException(_mapFirebaseAuthError(e.code));
    } catch (e) {
      throw ServerException('Erro ao excluir conta: $e');
    }
  }

  Future<void> _saveUserToFirestore(UserModel user) async {
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .set(user.toMap(), SetOptions(merge: true));
  }

  String _mapFirebaseAuthError(String code) {
    return switch (code) {
      'user-not-found' => 'Nenhuma conta encontrada com este e-mail',
      'wrong-password' => 'Senha incorreta',
      'invalid-credential' => 'E-mail ou senha incorretos',
      'email-already-in-use' => 'Este e-mail já está em uso',
      'weak-password' => 'A senha é muito fraca (mínimo 6 caracteres)',
      'requires-recent-login' =>
        'Por segurança, faça login novamente antes de concluir esta ação',
      'invalid-email' => 'E-mail inválido',
      'user-disabled' => 'Esta conta foi desativada',
      'too-many-requests' => 'Muitas tentativas. Tente novamente mais tarde',
      'operation-not-allowed' => 'Método de login não habilitado',
      'network-request-failed' => 'Sem conexão com a internet',
      'invalid-phone-number' => 'O formato do número de telefone é inválido',
      'invalid-verification-code' => 'Código de verificação inválido',
      'invalid-verification-id' => 'ID de verificação inválido',
      'quota-exceeded' => 'Cota diária de SMS excedida no Firebase',
      'app-not-authorized' =>
        'App não autorizado no Firebase (configure SHA-1/SHA-256 no console)',
      'missing-client-identifier' =>
        'Identificador ausente (adicione SHA-1 e SHA-256 no Firebase Console)',
      'captcha-check-failed' =>
        'Falha na validação de segurança (Play Integrity / reCAPTCHA)',
      'billing-not-enabled' =>
        'Envio de SMS bloqueado pelo Firebase (necessário plano Blaze ou número de teste)',
      _ => 'Erro de autenticação ($code)',
    };
  }
}
