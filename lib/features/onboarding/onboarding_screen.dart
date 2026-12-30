import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/main_navigation.dart';
import '../../services/preferences_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int _currentPage = 0;
  bool _isSaving = false;

  static const List<_OnboardingData> _pages = [
    _OnboardingData(
      icon: Icons.favorite_border_rounded,
      title: 'Kenali kesehatanmu.',
      description:
          'Catat kondisi kesehatan, berat badan, '
          'tekanan darah, dan berbagai informasi '
          'kesehatan pribadi dalam satu aplikasi.',
    ),

    _OnboardingData(
      icon: Icons.water_drop_outlined,
      title: 'Bangun kebiasaan sehat.',
      description:
          'Pantau konsumsi air, durasi tidur, '
          'aktivitas fisik, serta kebiasaan '
          'harianmu dengan lebih teratur.',
    ),

    _OnboardingData(
      icon: Icons.insights_rounded,
      title: 'Lihat perkembanganmu.',
      description:
          'Pahami perkembangan kebiasaanmu melalui '
          'statistik, target harian, dan laporan '
          'kesehatan pribadi.',
    ),
  ];

  bool get _isLastPage => _currentPage == _pages.length - 1;

  // =====================================================
  // ONBOARDING ACTIONS
  // =====================================================

  Future<void> _finishOnboarding() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await PreferencesService.completeOnboarding();

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigation()),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan pengaturan. Coba lagi.')),
      );
    }
  }

  void _nextPage() {
    if (_isSaving) return;

    if (_isLastPage) {
      _finishOnboarding();
      return;
    }

    if (!_pageController.hasClients) return;

    _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _previousPage() {
    if (_isSaving || _currentPage == 0) return;

    if (!_pageController.hasClients) return;

    _pageController.previousPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // =====================================================
  // MAIN LAYOUT
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),

            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),

              child: Column(
                children: [
                  _buildHeader(context),

                  const SizedBox(height: 12),

                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _pages.length,

                      physics: _isSaving
                          ? const NeverScrollableScrollPhysics()
                          : const PageScrollPhysics(),

                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                        });
                      },

                      itemBuilder: (context, index) {
                        return _buildPage(context, _pages[index], index);
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  _buildIndicators(context),

                  const SizedBox(height: 24),

                  _buildNavigation(context),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // HEADER
  // =====================================================

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        const AppLogo(size: 44),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            AppConstants.appName,

            maxLines: 1,
            overflow: TextOverflow.ellipsis,

            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.7,
            ),
          ),
        ),

        TextButton(
          onPressed: _isSaving ? null : _finishOnboarding,

          child: const Text('Lewati'),
        ),
      ],
    );
  }

  // =====================================================
  // ONBOARDING PAGE
  // =====================================================

  Widget _buildPage(BuildContext context, _OnboardingData page, int index) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            Container(
              width: 176,
              height: 176,

              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),

              child: Center(
                child: Container(
                  width: 136,
                  height: 136,

                  decoration: BoxDecoration(
                    shape: BoxShape.circle,

                    color: colors.onPrimaryContainer.withValues(alpha: 0.06),
                  ),

                  child: Icon(
                    page.icon,
                    size: 72,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            Text(
              page.title,

              textAlign: TextAlign.center,

              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),

            const SizedBox(height: 16),

            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),

              child: Text(
                page.description,

                textAlign: TextAlign.center,

                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.7,
                ),
              ),
            ),

            if (index == _pages.length - 1) ...[
              const SizedBox(height: 24),
              _buildDisclaimer(context),
            ],
          ],
        ),
      ),
    );
  }

  // =====================================================
  // HEALTH DISCLAIMER
  // =====================================================

  Widget _buildDisclaimer(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.07),

        borderRadius: BorderRadius.circular(18),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(Icons.info_outline_rounded, color: colors.primary, size: 20),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              AppConstants.healthDisclaimer,

              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // PAGE INDICATORS
  // =====================================================

  Widget _buildIndicators(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,

      children: List.generate(_pages.length, (index) {
        final isActive = index == _currentPage;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),

          margin: const EdgeInsets.symmetric(horizontal: 4),

          width: isActive ? 26 : 8,
          height: 8,

          decoration: BoxDecoration(
            color: isActive ? colors.primary : colors.outlineVariant,

            borderRadius: BorderRadius.circular(12),
          ),
        );
      }),
    );
  }

  // =====================================================
  // NAVIGATION
  // =====================================================

  Widget _buildNavigation(BuildContext context) {
    return Row(
      children: [
        if (_currentPage > 0) ...[
          OutlinedButton(
            onPressed: _isSaving ? null : _previousPage,

            style: OutlinedButton.styleFrom(
              minimumSize: const Size(56, 56),
              padding: const EdgeInsets.all(14),
            ),

            child: const Icon(Icons.arrow_back_rounded),
          ),

          const SizedBox(width: 12),
        ],

        Expanded(
          child: SizedBox(
            height: 56,

            child: FilledButton(
              onPressed: _isSaving ? null : _nextPage,

              child: _isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,

                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isLastPage ? 'Mulai Sekarang' : 'Lanjutkan'),
            ),
          ),
        ),
      ],
    );
  }
}

// =====================================================
// ONBOARDING DATA
// =====================================================

class _OnboardingData {
  final IconData icon;
  final String title;
  final String description;

  const _OnboardingData({
    required this.icon,
    required this.title,
    required this.description,
  });
}
