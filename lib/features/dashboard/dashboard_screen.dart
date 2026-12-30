import '../mood/mood_screen.dart';
import '../mood/widgets/mood_summary_card.dart';
import '../../providers/mood_provider.dart';
import '../../core/widgets/app_card.dart';
import '../activity/activity_screen.dart';
import '../sleep/sleep_screen.dart';
import '../hydration/hydration_screen.dart';
import '../health/health_screen.dart';
import '../symptoms/symptom_screen.dart';
import '../../providers/symptom_provider.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/health_metric_card.dart';
import '../../core/widgets/progress_card.dart';
import '../../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static const Color _forest = Color(0xFF24473E);
  static const Color _sage = Color(0xFF789487);
  static const Color _blue = Color(0xFF638C9C);
  static const Color _purple = Color(0xFF8982A5);
  static const Color _orange = Color(0xFFB28A63);
  static const Color _red = Color(0xFFB76E79);

  String _formatNumber(double? value) {
    if (value == null) return '--';

    return value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1);
  }

  String _greeting() {
    final hour = DateTime.now().hour;

    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';

    return 'Selamat malam';
  }

  String _dateLabel() {
    final now = DateTime.now();

    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${days[now.weekday - 1]}, '
        '${now.day} ${months[now.month - 1]} '
        '${now.year}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);

    return dashboard.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48),
              const SizedBox(height: 16),
              const Text(
                'Data kesehatan belum dapat dimuat.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  ref.invalidate(dashboardProvider);
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      ),
      data: (data) {
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(moodLogsProvider);
            ref.invalidate(symptomLogsProvider);
            ref.invalidate(dashboardProvider);

            await ref.read(dashboardProvider.future);
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 600;

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(isTablet ? 32 : 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(context, data),

                        const SizedBox(height: 24),

                        _buildDailyOverview(context, data),

                        const SizedBox(height: 28),

                        _buildSectionTitle(
                          context,
                          'Ringkasan kesehatan',
                          'Catatan kesehatan terakhirmu',
                        ),

                        const SizedBox(height: 16),

                        _buildHealthMetrics(context, data),

                        const SizedBox(height: 28),

                        _buildSectionTitle(
                          context,
                          'Kebiasaan harian',
                          'Pantau perkembangan targetmu',
                        ),

                        const SizedBox(height: 16),

                        _buildDailyHabits(context, data),

                        const SizedBox(height: 28),

                        const _DashboardMoodCard(),

                        const SizedBox(height: 12),

                        const _DashboardSymptomCard(),

                        const SizedBox(height: 24),

                        _buildHealthTip(context),

                        const SizedBox(height: 16),

                        _buildDisclaimer(context),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, DashboardData data) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'yuksehat.',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.2,
              ),
            ),
            const Spacer(),
            CircleAvatar(
              radius: 22,
              backgroundColor: theme.colorScheme.primary.withValues(
                alpha: 0.12,
              ),
              child: Icon(
                Icons.person_outline_rounded,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),

        const SizedBox(height: 26),

        Text(
          _dateLabel(),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          '${_greeting()},\n${data.userName}!',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.2,
            letterSpacing: -0.8,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          AppConstants.appTagline,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildDailyOverview(BuildContext context, DashboardData data) {
    final percentage = (data.dailyProgress * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _forest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PROGRES HARI INI',
                  style: TextStyle(
                    color: Color(0xFFDCE6DF),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  '${data.completedGoals} dari 4 target',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Setiap langkah kecil berarti.',
                  style: TextStyle(
                    color: Color(0xFFDCE6DF),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          SizedBox(
            width: 84,
            height: 84,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: data.dailyProgress,
                    strokeWidth: 7,
                    backgroundColor: Colors.white24,
                    color: const Color(0xFFC6E1CC),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  '$percentage%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    BuildContext context,
    String title,
    String subtitle,
  ) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildHealthMetrics(BuildContext context, DashboardData data) {
    void openHealthScreen() {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const Scaffold(body: SafeArea(child: HealthScreen())),
        ),
      );
    }

    return _buildResponsiveCards(
      maxColumns: 3,
      minCardWidth: 160,
      children: [
        HealthMetricCard(
          title: 'Berat badan',
          value: _formatNumber(data.weight),
          unit: 'kg',
          icon: Icons.monitor_weight_outlined,
          color: _sage,
          onTap: openHealthScreen,
        ),

        HealthMetricCard(
          title: 'Indeks massa tubuh',
          value: _formatNumber(data.bmi),
          unit: 'kg/m²',
          icon: Icons.analytics_outlined,
          color: _blue,
          onTap: openHealthScreen,
        ),

        HealthMetricCard(
          title: 'Tekanan darah',
          value: data.bloodPressure,
          unit: 'mmHg',
          icon: Icons.favorite_border_rounded,
          color: _red,
          onTap: openHealthScreen,
        ),

        HealthMetricCard(
          title: 'Detak jantung',
          value: data.heartRate?.toString() ?? '--',
          unit: 'bpm',
          icon: Icons.monitor_heart_outlined,
          color: _red,
          onTap: openHealthScreen,
        ),

        HealthMetricCard(
          title: 'Suhu tubuh',
          value: _formatNumber(data.temperature),
          unit: '°C',
          icon: Icons.thermostat_rounded,
          color: _orange,
          onTap: openHealthScreen,
        ),

        HealthMetricCard(
          title: 'Tinggi badan',
          value: _formatNumber(data.height),
          unit: 'cm',
          icon: Icons.height_rounded,
          color: _purple,
          onTap: openHealthScreen,
        ),
      ],
    );
  }

  Widget _buildDailyHabits(BuildContext context, DashboardData data) {
    return _buildResponsiveCards(
      maxColumns: 2,
      minCardWidth: 280,
      children: [
        ProgressCard(
          title: 'Konsumsi air',
          current: data.waterTotal.toDouble(),
          target: data.waterGoal.toDouble(),
          unit: 'ml',
          icon: Icons.water_drop_outlined,
          color: _blue,
          onTap: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const HydrationScreen()));
          },
        ),

        ProgressCard(
          title: 'Durasi tidur',
          current: data.sleepHours,
          target: data.sleepGoal,
          unit: 'jam',
          icon: Icons.bedtime_outlined,
          color: _purple,
          onTap: () {
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const SleepScreen()));
          },
        ),

        ProgressCard(
          title: 'Langkah kaki',
          current: data.steps.toDouble(),
          target: data.stepGoal.toDouble(),
          unit: 'langkah',
          icon: Icons.directions_walk_rounded,
          color: _sage,
          onTap: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const ActivityScreen()));
          },
        ),

        ProgressCard(
          title: 'Aktivitas fisik',
          current: data.activityMinutes.toDouble(),
          target: data.activityGoal.toDouble(),
          unit: 'menit',
          icon: Icons.fitness_center_rounded,
          color: _orange,
          onTap: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const ActivityScreen()));
          },
        ),
      ],
    );
  }

  Widget _buildResponsiveCards({
    required List<Widget> children,
    required int maxColumns,
    required double minCardWidth,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;

        final columns =
            ((constraints.maxWidth + spacing) / (minCardWidth + spacing))
                .floor()
                .clamp(1, maxColumns)
                .toInt();

        final cardWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: children.map((child) {
            return SizedBox(width: cardWidth, child: child);
          }).toList(),
        );
      },
    );
  }

  Widget _buildHealthTip(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            color: theme.colorScheme.primary,
            size: 28,
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tips sehat hari ini',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Luangkan waktu untuk bergerak '
                  'secara berkala, terutama jika '
                  'kamu banyak duduk sepanjang hari.',
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimer(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 17,
          color: theme.colorScheme.onSurfaceVariant,
        ),

        const SizedBox(width: 8),

        Expanded(
          child: Text(
            AppConstants.healthDisclaimer,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardMoodCard extends ConsumerWidget {
  const _DashboardMoodCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final moodsAsync = ref.watch(moodLogsProvider);

    final mood = ref.watch(todayMoodProvider);

    final color = MoodAppearance.color(mood?.moodLevel ?? 0);

    final String description;

    if (moodsAsync.isLoading) {
      description = 'Memuat catatan suasana hati...';
    } else if (moodsAsync.hasError) {
      description = 'Buka untuk memuat ulang catatan.';
    } else if (mood == null) {
      description = 'Bagaimana perasaanmu hari ini?';
    } else {
      description = moodLabel(mood.moodLevel);
    }

    return AppCard(
      padding: const EdgeInsets.all(20),

      onTap: () {
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const MoodScreen()));
      },

      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,

            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),

              borderRadius: BorderRadius.circular(16),
            ),

            child: Icon(
              mood == null
                  ? Icons.sentiment_satisfied_outlined
                  : MoodAppearance.icon(mood.moodLevel),

              color: color,

              size: 32,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'Suasana hati',

                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  description,

                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),

                if (mood != null &&
                    !moodsAsync.isLoading &&
                    !moodsAsync.hasError) ...[
                  const SizedBox(height: 6),

                  Text(
                    'Lihat catatan hari ini',

                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 8),

          Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _DashboardSymptomCard extends ConsumerWidget {
  const _DashboardSymptomCard();

  static const Color _sage = Color(0xFF789487);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final symptomsAsync = ref.watch(symptomLogsProvider);

    final todayCount = ref.watch(todaySymptomCountProvider);

    final String description;

    if (symptomsAsync.isLoading) {
      description = 'Memuat catatan gejala...';
    } else if (symptomsAsync.hasError) {
      description = 'Buka untuk memuat ulang catatan.';
    } else if (todayCount == 0) {
      description = 'Belum ada catatan hari ini.';
    } else {
      description = '$todayCount catatan hari ini';
    }

    return AppCard(
      padding: const EdgeInsets.all(20),

      onTap: () {
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const SymptomScreen()));
      },

      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,

            decoration: BoxDecoration(
              color: _sage.withValues(alpha: 0.14),

              borderRadius: BorderRadius.circular(16),
            ),

            child: const Icon(Icons.healing_outlined, color: _sage, size: 30),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'Catatan gejala',

                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  description,

                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Icon(
            Icons.chevron_right_rounded,

            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
