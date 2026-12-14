import 'package:shared_preferences/shared_preferences.dart';

class OnboardingStorage {
  OnboardingStorage._();

  static const String clientOnboardingKey = 'onboarding_client_seen_v1';

  static String barberTourKey(String uid) => 'onboarding_barber_tour_v1_$uid';

  static Future<bool> hasSeenClientOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(clientOnboardingKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> markClientOnboardingSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(clientOnboardingKey, true);
    } catch (_) {
      // Ignore storage failures in test/unsupported environments.
    }
  }

  static Future<bool> hasSeenBarberTour(String uid) async {
    if (uid.trim().isEmpty) return true;
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(barberTourKey(uid)) ?? false;
    } catch (_) {
      return true;
    }
  }

  static Future<void> markBarberTourSeen(String uid) async {
    if (uid.trim().isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(barberTourKey(uid), true);
    } catch (_) {
      // Ignore storage failures in test/unsupported environments.
    }
  }
}
