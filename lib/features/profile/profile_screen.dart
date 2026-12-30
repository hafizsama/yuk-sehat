import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_constants.dart';

import '../../models/user_profile.dart';

import '../../providers/profile_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/dashboard_provider.dart';

import '../goals/goals_screen.dart';
import '../reports/health_report_screen.dart';
import '../medication/schedule_screen.dart';

import 'profile_form_screen.dart';
import 'theme_settings_screen.dart';
import 'privacy_screen.dart';
import 'about_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const Color _forest = Color(0xFF24473E);

  static const Color _sage = Color(0xFF789487);

  static const Color _blue = Color(0xFF487EA6);

  static const Color _gold = Color(0xFFB58A42);

  static const Color _purple = Color(0xFF8076AC);

  // ==========================================
  // NAVIGATION
  // ==========================================

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  Future<void> _editProfile(
    BuildContext context,

    WidgetRef ref,

    UserProfile? profile,
  ) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ProfileFormScreen(profile: profile)),
    );

    if (!context.mounted || saved != true) {
      return;
    }

    ref.invalidate(dashboardProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil berhasil diperbarui.')),
    );
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final profileAsync = ref.watch(profileProvider);

    final themeAsync = ref.watch(themeProvider);

    final themeLabel = themeAsync.when(
      loading: () => 'Memuat pengaturan...',

      error: (error, stackTrace) => 'Pengaturan belum dapat dimuat',

      data: (mode) => _getThemeLabel(mode),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),

        automaticallyImplyLeading: false,

        centerTitle: false,
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(profileProvider.notifier).refreshProfile();
        },

        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth >= 600;

            final isWide = constraints.maxWidth >= 850;

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),

              padding: EdgeInsets.all(isTablet ? 32 : 20),

              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Expanded(
                              child: _buildProfileSection(
                                context,

                                ref,

                                profileAsync,
                              ),
                            ),

                            const SizedBox(width: 24),

                            Expanded(
                              child: _buildMenuSection(context, themeLabel),
                            ),
                          ],
                        )
                      else ...[
                        _buildProfileSection(context, ref, profileAsync),

                        const SizedBox(height: 28),

                        _buildMenuSection(context, themeLabel),
                      ],

                      const SizedBox(height: 32),

                      Center(
                        child: Column(
                          children: [
                            Text(
                              'Yuk Sehat',

                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              'Versi '
                              '${AppConstants.appVersion}',

                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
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

  // ==========================================
  // PROFILE SECTION
  // ==========================================

  Widget _buildProfileSection(
    BuildContext context,

    WidgetRef ref,

    AsyncValue<UserProfile?> profileAsync,
  ) {
    final theme = Theme.of(context);

    return profileAsync.when(
      loading: () => Container(
        width: double.infinity,

        padding: const EdgeInsets.all(32),

        decoration: BoxDecoration(
          color: theme.colorScheme.surface,

          borderRadius: BorderRadius.circular(20),
        ),

        child: const Center(child: CircularProgressIndicator()),
      ),

      error: (error, stackTrace) => Container(
        width: double.infinity,

        padding: const EdgeInsets.all(24),

        decoration: BoxDecoration(
          color: theme.colorScheme.surface,

          borderRadius: BorderRadius.circular(20),

          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),

        child: Column(
          children: [
            Icon(
              Icons.error_outline_rounded,

              color: theme.colorScheme.error,

              size: 40,
            ),

            const SizedBox(height: 12),

            const Text('Profil tidak dapat dimuat.'),

            const SizedBox(height: 12),

            OutlinedButton(
              onPressed: () {
                ref.invalidate(profileProvider);
              },

              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),

      data: (profile) => Column(
        children: [
          _buildProfileHeader(context, ref, profile),

          if (profile != null) ...[
            const SizedBox(height: 16),

            _buildPersonalInformation(context, profile),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // PROFILE HEADER
  // ==========================================

  Widget _buildProfileHeader(
    BuildContext context,

    WidgetRef ref,

    UserProfile? profile,
  ) {
    final name = profile?.name.trim() ?? '';

    final displayName = name.isEmpty ? 'Lengkapi profilmu' : name;

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: _forest,

        borderRadius: BorderRadius.circular(24),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,

                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),

                  shape: BoxShape.circle,
                ),

                child: const Icon(
                  Icons.person_outline_rounded,

                  color: Colors.white,

                  size: 34,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      displayName,

                      maxLines: 2,

                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        color: Colors.white,

                        fontSize: 22,

                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Profil kesehatan pribadi',

                      style: TextStyle(color: Color(0xFFDCE5DF), fontSize: 12),
                    ),
                  ],
                ),
              ),

              IconButton(
                tooltip: profile == null ? 'Lengkapi profil' : 'Edit profil',

                onPressed: () {
                  _editProfile(context, ref, profile);
                },

                icon: const Icon(Icons.edit_outlined, color: Colors.white),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Divider(color: Colors.white.withValues(alpha: 0.22)),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildBodyMetric(
                  label: 'Tinggi badan',

                  value: _formatMeasurement(profile?.height, 'cm'),
                ),
              ),

              Container(
                width: 1,
                height: 40,

                color: Colors.white.withValues(alpha: 0.22),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: _buildBodyMetric(
                  label: 'Berat badan',

                  value: _formatMeasurement(profile?.weight, 'kg'),
                ),
              ),
            ],
          ),

          if (profile == null) ...[
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,

              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFDCE5DF),

                  foregroundColor: _forest,
                ),

                onPressed: () {
                  _editProfile(context, ref, null);
                },

                child: const Text('Lengkapi profil'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // BODY METRIC
  // ==========================================

  Widget _buildBodyMetric({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          label,

          style: const TextStyle(color: Color(0xFFDCE5DF), fontSize: 12),
        ),

        const SizedBox(height: 6),

        Text(
          value,

          style: const TextStyle(
            color: Colors.white,

            fontSize: 21,

            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // PERSONAL INFORMATION
  // ==========================================

  Widget _buildPersonalInformation(BuildContext context, UserProfile profile) {
    final theme = Theme.of(context);

    final date = profile.birthDate;

    final gender = profile.gender;

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: theme.colorScheme.surface,

        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Informasi pribadi',

            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 16),

          _buildInformationRow(
            context: context,

            label: 'Jenis kelamin',

            value: gender == null || gender.trim().isEmpty
                ? 'Belum diisi'
                : gender,
          ),

          const SizedBox(height: 12),

          _buildInformationRow(
            context: context,

            label: 'Tanggal lahir',

            value: date == null
                ? 'Belum diisi'
                : DateFormat('dd/MM/yyyy').format(date),
          ),
        ],
      ),
    );
  }

  Widget _buildInformationRow({
    required BuildContext context,

    required String label,

    required String value,
  }) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Expanded(
          child: Text(
            label,

            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),

        const SizedBox(width: 12),

        Flexible(
          child: Text(
            value,

            textAlign: TextAlign.end,

            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // MENU SECTION
  // ==========================================

  Widget _buildMenuSection(BuildContext context, String themeLabel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        _buildSectionTitle(context, 'Kesehatan'),

        const SizedBox(height: 12),

        _buildMenuGroup(
          context: context,

          children: [
            _buildMenuTile(
              context: context,

              title: 'Target kesehatan',

              subtitle: 'Atur target harianmu',

              icon: Icons.flag_outlined,

              color: _sage,

              onTap: () {
                _openScreen(context, const GoalsScreen());
              },
            ),

            const Divider(height: 1),

            _buildMenuTile(
              context: context,

              title: 'Laporan kesehatan',

              subtitle: 'Lihat dan bagikan laporan PDF',

              icon: Icons.picture_as_pdf_outlined,

              color: _blue,

              onTap: () {
                _openScreen(context, const HealthReportScreen());
              },
            ),

            const Divider(height: 1),

            _buildMenuTile(
              context: context,

              title: 'Jadwal dan pengingat obat',

              subtitle: 'Kelola jadwal pribadimu',

              icon: Icons.notifications_none_rounded,

              color: _gold,

              onTap: () {
                _openScreen(context, const ScheduleScreen());
              },
            ),
          ],
        ),

        const SizedBox(height: 28),

        _buildSectionTitle(context, 'Pengaturan'),

        const SizedBox(height: 12),

        _buildMenuGroup(
          context: context,

          children: [
            _buildMenuTile(
              context: context,

              title: 'Tema aplikasi',

              subtitle: themeLabel,

              icon: Icons.settings_brightness_rounded,

              color: _purple,

              onTap: () {
                _openScreen(context, const ThemeSettingsScreen());
              },
            ),

            const Divider(height: 1),

            _buildMenuTile(
              context: context,

              title: 'Privasi dan data',

              subtitle: 'Kelola informasi pribadi',

              icon: Icons.privacy_tip_outlined,

              color: _sage,

              onTap: () {
                _openScreen(context, const PrivacyScreen());
              },
            ),

            const Divider(height: 1),

            _buildMenuTile(
              context: context,

              title: 'Tentang Yuk Sehat',

              subtitle: 'Versi dan informasi aplikasi',

              icon: Icons.info_outline_rounded,

              color: _blue,

              onTap: () {
                _openScreen(context, const AboutScreen());
              },
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================
  // MENU GROUP
  // ==========================================

  Widget _buildMenuGroup({
    required BuildContext context,

    required List<Widget> children,
  }) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),

        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),

      clipBehavior: Clip.antiAlias,

      child: Column(children: children),
    );
  }

  // ==========================================
  // MENU TILE
  // ==========================================

  Widget _buildMenuTile({
    required BuildContext context,

    required String title,

    required String subtitle,

    required IconData icon,

    required Color color,

    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),

      onTap: onTap,

      leading: Container(
        width: 44,
        height: 44,

        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),

          borderRadius: BorderRadius.circular(12),
        ),

        child: Icon(icon, color: color, size: 23),
      ),

      title: Text(
        title,

        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),

      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),

        child: Text(
          subtitle,

          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),

      trailing: Icon(
        Icons.chevron_right_rounded,

        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  // ==========================================
  // SECTION TITLE
  // ==========================================

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,

      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    );
  }

  // ==========================================
  // FORMATTERS
  // ==========================================

  String _getThemeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'Mengikuti sistem',

      ThemeMode.light => 'Mode terang',

      ThemeMode.dark => 'Mode gelap',
    };
  }

  String _formatMeasurement(double? value, String unit) {
    if (value == null || !value.isFinite || value <= 0) {
      return '-';
    }

    final formatter = NumberFormat.decimalPattern('id_ID');

    formatter.maximumFractionDigits = 1;

    return '${formatter.format(value)} $unit';
  }
}
