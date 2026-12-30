import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/main_navigation.dart';
import '../../services/preferences_service.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const Color _forest = Color(0xFF24473E);
  static const Color _sage = Color(0xFFDCE6DF);

  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      await Future.delayed(const Duration(milliseconds: 1800));

      final completed = await PreferencesService.isOnboardingCompleted();

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              completed ? const MainNavigation() : const OnboardingScreen(),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _hasError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _forest,

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 480,
                    minHeight: constraints.maxHeight,
                  ),

                  child: Padding(
                    padding: const EdgeInsets.all(24),

                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        const SizedBox(height: 32),

                        _buildBrand(),

                        const SizedBox(height: 32),

                        _buildFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // =====================================================
  // BRAND
  // =====================================================

  Widget _buildBrand() {
    return Column(
      mainAxisSize: MainAxisSize.min,

      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 32,
                offset: const Offset(0, 12),
              ),
            ],
          ),

          child: const AppLogo(size: 148),
        ),

        const SizedBox(height: 28),

        const Text(
          AppConstants.appName,

          textAlign: TextAlign.center,

          style: TextStyle(
            color: Colors.white,
            fontSize: 38,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.2,
          ),
        ),

        const SizedBox(height: 12),

        const Text(
          AppConstants.appTagline,

          textAlign: TextAlign.center,

          style: TextStyle(
            color: _sage,
            fontSize: 15,
            height: 1.6,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  // =====================================================
  // LOADING AND VERSION
  // =====================================================

  Widget _buildFooter() {
    return Column(
      mainAxisSize: MainAxisSize.min,

      children: [
        if (_hasError)
          TextButton.icon(
            onPressed: () {
              setState(() {
                _hasError = false;
              });

              _initializeApp();
            },

            icon: const Icon(Icons.refresh_rounded, color: Colors.white),

            label: const Text(
              'Gagal memuat. Coba lagi',
              style: TextStyle(color: Colors.white),
            ),
          )
        else
          const SizedBox(
            width: 96,

            child: LinearProgressIndicator(
              color: _sage,
              backgroundColor: Color(0xFF527268),
              minHeight: 3,
            ),
          ),

        const SizedBox(height: 24),

        const Text(
          'Versi ${AppConstants.appVersion}',

          style: TextStyle(color: _sage, fontSize: 12, letterSpacing: 0.5),
        ),

        const SizedBox(height: 8),
      ],
    );
  }
}
