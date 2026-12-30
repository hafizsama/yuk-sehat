import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_logo.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const Color _forest = Color(0xFF24473E);
  static const Color _sage = Color(0xFF789487);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Tentang aplikasi'), centerTitle: false),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.all(constraints.maxWidth >= 600 ? 32 : 20),

              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),

                  child: Column(
                    children: [
                      _buildBrandCard(),

                      const SizedBox(height: 24),

                      _buildInformationCard(
                        context: context,

                        icon: Icons.favorite_border_rounded,

                        title: 'Tentang Yuk Sehat',

                        description:
                            'Yuk Sehat merupakan aplikasi '
                            'pencatatan kesehatan pribadi '
                            'untuk membantu pengguna '
                            'memantau aktivitas dan '
                            'kebiasaan sehari-hari.',
                      ),

                      const SizedBox(height: 14),

                      _buildInformationCard(
                        context: context,

                        icon: Icons.dashboard_outlined,

                        title: 'Fitur aplikasi',

                        description:
                            'Catatan kesehatan, hidrasi, '
                            'tidur, aktivitas fisik, '
                            'jadwal obat, suasana hati, '
                            'catatan gejala, statistik, '
                            'dan laporan kesehatan PDF.',
                      ),

                      const SizedBox(height: 14),

                      _buildInformationCard(
                        context: context,

                        icon: Icons.info_outline_rounded,

                        title: 'Batasan penggunaan',

                        description:
                            '${AppConstants.healthDisclaimer} '
                            'Notifikasi obat merupakan '
                            'pengingat tambahan dan bukan '
                            'pengganti petunjuk penggunaan '
                            'obat dari tenaga kesehatan.',
                      ),

                      const SizedBox(height: 14),

                      _buildInformationCard(
                        context: context,

                        icon: Icons.school_outlined,

                        title: 'Pengembangan aplikasi',

                        description:
                            'Dikembangkan sebagai proyek '
                            'Ujian Akhir Semester '
                            'pengembangan aplikasi mobile '
                            'menggunakan Flutter, Dart, '
                            'Riverpod, dan SQLite.',
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,

                        child: OutlinedButton.icon(
                          onPressed: () {
                            showLicensePage(
                              context: context,

                              applicationName: AppConstants.appName,

                              applicationVersion: AppConstants.appVersion,

                              applicationIcon: const AppLogo(size: 64),
                            );
                          },

                          icon: const Icon(Icons.description_outlined),

                          label: const Text('Lisensi pustaka'),
                        ),
                      ),

                      const SizedBox(height: 28),

                      Text(
                        AppConstants.appName,

                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,

                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        'Versi ${AppConstants.appVersion}',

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
        ),
      ),
    );
  }

  // =====================================================
  // BRAND CARD
  // =====================================================

  Widget _buildBrandCard() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(28),

      decoration: BoxDecoration(
        color: _forest,

        borderRadius: BorderRadius.circular(24),
      ),

      child: Column(
        children: [
          const AppLogo(size: 110),

          const SizedBox(height: 24),

          const Text(
            AppConstants.appName,

            textAlign: TextAlign.center,

            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            AppConstants.appTagline,

            textAlign: TextAlign.center,

            style: TextStyle(
              color: Color(0xFFDCE5DF),
              fontSize: 14,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),

            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),

              borderRadius: BorderRadius.circular(30),
            ),

            child: const Text(
              'Versi ${AppConstants.appVersion}',

              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // INFORMATION CARD
  // =====================================================

  Widget _buildInformationCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String description,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: theme.colorScheme.surface,

        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            width: 44,
            height: 44,

            decoration: BoxDecoration(
              color: _sage.withValues(alpha: 0.12),

              borderRadius: BorderRadius.circular(12),
            ),

            child: Icon(icon, color: _sage, size: 24),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  description,

                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,

                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
