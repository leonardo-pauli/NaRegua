import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:barber_flow/app.dart';
import 'package:barber_flow/core/di/injection_container.dart';
import 'package:barber_flow/core/services/notification_service.dart';
import 'package:barber_flow/core/theme/theme_controller.dart';
import 'package:barber_flow/features/home/presentation/state/favorites_state.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load envs
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("Failed to load .env file: $e");
  }

  // Dependency Injection
  configureDependencies();

  // Initialize Firebase
  if (Firebase.apps.isEmpty) {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } else {
      await Firebase.initializeApp();
    }
  }

  // Initialize Push & Local Notifications
  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await NotificationService.instance.initialize();
  }

  // Initialize Google Sign-In with Web Client ID
  try {
    final googleWebClientId = dotenv.env['GOOGLE_WEB_CLIENT_ID'];
    await GoogleSignIn.instance.initialize(
      clientId: googleWebClientId,
      serverClientId: kIsWeb ? null : googleWebClientId,
    );
  } catch (e) {
    debugPrint("Failed to initialize GoogleSignIn: $e");
  }

  // Load locally persisted preferences for instant UI display
  await Future.wait([
    favoritesStore.loadLocal(),
    ThemeController.instance.load(),
  ]);

  runApp(const App());
}
