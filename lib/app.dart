import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';

import 'features/onboarding/splash_screen.dart';

import 'providers/theme_provider.dart';

class YukSehatApp extends ConsumerWidget {
  const YukSehatApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode =
        ref.watch(themeProvider).asData?.value ?? ThemeMode.system;

    return MaterialApp(
      title: AppConstants.appName,

      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,

      darkTheme: AppTheme.darkTheme,

      themeMode: themeMode,

      home: const SplashScreen(),
    );
  }
}
