import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  PreferencesService._();

  static const String _onboardingKey = 'onboarding_completed';

  static const String _themeModeKey = 'theme_mode';

  // ==========================================
  // ONBOARDING
  // ==========================================

  static Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(_onboardingKey) ?? false;
  }

  static Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();

    final saved = await prefs.setBool(_onboardingKey, true);

    if (!saved) {
      throw StateError('Gagal menyimpan status onboarding.');
    }
  }

  static Future<void> resetOnboarding() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_onboardingKey);
  }

  // ==========================================
  // THEME MODE
  // ==========================================

  static Future<String> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_themeModeKey) ?? 'system';
  }

  static Future<void> saveThemeMode(String themeMode) async {
    if (!['system', 'light', 'dark'].contains(themeMode)) {
      throw ArgumentError('Mode tema tidak valid.');
    }

    final prefs = await SharedPreferences.getInstance();

    final saved = await prefs.setString(_themeModeKey, themeMode);

    if (!saved) {
      throw StateError('Gagal menyimpan pengaturan tema.');
    }
  }
}
