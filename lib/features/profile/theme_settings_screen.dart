import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/theme_provider.dart';

class ThemeSettingsScreen extends ConsumerStatefulWidget {
  const ThemeSettingsScreen({super.key});

  @override
  ConsumerState<ThemeSettingsScreen> createState() =>
      _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends ConsumerState<ThemeSettingsScreen> {
  static const Color _forest = Color(0xFF24473E);

  bool _isSaving = false;

  // ==========================================
  // CHANGE THEME
  // ==========================================

  Future<void> _changeTheme(ThemeMode mode) async {
    if (_isSaving) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await ref.read(themeProvider.notifier).setThemeMode(mode);
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal menyimpan pengaturan tema. '
            'Silakan coba kembali.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final themeAsync = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tema aplikasi'), centerTitle: false),

      body: SafeArea(
        child: themeAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),

          error: (error, stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  const Text(
                    'Pengaturan tema tidak dapat dimuat.',

                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 16),

                  FilledButton(
                    onPressed: () {
                      ref.invalidate(themeProvider);
                    },

                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          ),

          data: (selectedMode) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final isTablet = constraints.maxWidth >= 600;

                return SingleChildScrollView(
                  padding: EdgeInsets.all(isTablet ? 32 : 20),

                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          _buildHeader(context),

                          const SizedBox(height: 28),

                          Text(
                            'Pilih tampilan',

                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          const SizedBox(height: 14),

                          _buildThemeOption(
                            context: context,

                            title: 'Mengikuti sistem',

                            description:
                                'Menyesuaikan tema '
                                'dengan pengaturan '
                                'perangkat.',

                            icon: Icons.settings_brightness_rounded,

                            mode: ThemeMode.system,

                            selectedMode: selectedMode,
                          ),

                          const SizedBox(height: 12),

                          _buildThemeOption(
                            context: context,

                            title: 'Mode terang',

                            description:
                                'Tampilan cerah '
                                'dengan latar terang.',

                            icon: Icons.light_mode_outlined,

                            mode: ThemeMode.light,

                            selectedMode: selectedMode,
                          ),

                          const SizedBox(height: 12),

                          _buildThemeOption(
                            context: context,

                            title: 'Mode gelap',

                            description:
                                'Tampilan dengan '
                                'latar gelap.',

                            icon: Icons.dark_mode_outlined,

                            mode: ThemeMode.dark,

                            selectedMode: selectedMode,
                          ),

                          const SizedBox(height: 20),

                          if (_isSaving) ...[
                            const LinearProgressIndicator(),

                            const SizedBox(height: 12),

                            const Center(child: Text('Menyimpan tema...')),
                          ],

                          const SizedBox(height: 8),

                          Text(
                            'Pilihan tema akan diterapkan '
                            'pada seluruh halaman dan '
                            'disimpan pada perangkat.',

                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: _forest,

        borderRadius: BorderRadius.circular(22),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            width: 54,
            height: 54,

            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),

              borderRadius: BorderRadius.circular(16),
            ),

            child: Icon(
              isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,

              color: Colors.white,

              size: 28,
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'Tampilan Yuk Sehat',

            style: TextStyle(
              color: Colors.white,

              fontSize: 22,

              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Sesuaikan tema aplikasi '
            'dengan kenyamananmu.',

            style: TextStyle(color: Color(0xFFDCE5DF), fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // THEME OPTION
  // ==========================================

  Widget _buildThemeOption({
    required BuildContext context,

    required String title,

    required String description,

    required IconData icon,

    required ThemeMode mode,

    required ThemeMode selectedMode,
  }) {
    final theme = Theme.of(context);

    final isSelected = selectedMode == mode;

    final primary = theme.colorScheme.primary;

    return Semantics(
      selected: isSelected,

      button: true,

      child: Material(
        color: isSelected
            ? primary.withValues(alpha: 0.08)
            : theme.colorScheme.surface,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),

          side: BorderSide(
            color: isSelected ? primary : theme.colorScheme.outlineVariant,

            width: isSelected ? 1.5 : 1,
          ),
        ),

        child: InkWell(
          borderRadius: BorderRadius.circular(18),

          onTap: _isSaving || isSelected ? null : () => _changeTheme(mode),

          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,

                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.12),

                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: Icon(icon, color: primary, size: 24),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        title,

                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        description,

                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,

                  color: isSelected ? primary : theme.colorScheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
