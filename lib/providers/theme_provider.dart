import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/preferences_service.dart';

final themeProvider = AsyncNotifierProvider<ThemeNotifier, ThemeMode>(
  ThemeNotifier.new,
);

class ThemeNotifier extends AsyncNotifier<ThemeMode> {
  // ==========================================
  // LOAD THEME
  // ==========================================

  @override
  Future<ThemeMode> build() async {
    final savedTheme = await PreferencesService.getThemeMode();

    return switch (savedTheme) {
      'light' => ThemeMode.light,

      'dark' => ThemeMode.dark,

      _ => ThemeMode.system,
    };
  }

  // ==========================================
  // UPDATE THEME
  // ==========================================

  Future<void> setThemeMode(ThemeMode mode) async {
    await PreferencesService.saveThemeMode(mode.name);

    state = AsyncData(mode);
  }
}
