import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../providers/goal_provider.dart';
import '../../providers/water_provider.dart';
import '../../providers/sleep_provider.dart';
import '../../providers/activity_provider.dart';

import '../hydration/widgets/water_goal_dialog.dart';
import '../sleep/widgets/sleep_goal_dialog.dart';
import '../activity/widgets/activity_goal_dialog.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  static const Color _forest = Color(0xFF24473E);

  static const Color _sage = Color(0xFF789487);

  static const Color _blue = Color(0xFF487EA6);

  static const Color _purple = Color(0xFF8076AC);

  static const Color _gold = Color(0xFFB58A42);

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(healthGoalsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Target kesehatan'), centerTitle: false),

      body: SafeArea(
        child: goalsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),

          error: (error, stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  Icon(
                    Icons.error_outline_rounded,

                    size: 52,

                    color: Theme.of(context).colorScheme.error,
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Target kesehatan tidak dapat dimuat.',

                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 12),

                  FilledButton.icon(
                    onPressed: () {
                      ref.invalidate(waterGoalSettingsProvider);

                      ref.invalidate(sleepGoalSettingsProvider);

                      ref.invalidate(activityGoalSettingsProvider);

                      ref.invalidate(healthGoalsProvider);
                    },

                    icon: const Icon(Icons.refresh_rounded),

                    label: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          ),

          data: (goals) {
            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(waterGoalSettingsProvider);

                ref.invalidate(sleepGoalSettingsProvider);

                ref.invalidate(activityGoalSettingsProvider);

                ref.invalidate(healthGoalsProvider);

                try {
                  await ref.read(healthGoalsProvider.future);
                } catch (_) {
                  // Error ditampilkan melalui
                  // goalsAsync.when.
                }
              },

              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isTablet = constraints.maxWidth >= 600;

                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),

                    padding: EdgeInsets.all(isTablet ? 32 : 20),

                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 900),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            _buildHeader(),

                            const SizedBox(height: 28),

                            _buildSectionTitle(context, 'Target harian'),

                            const SizedBox(height: 16),

                            if (constraints.maxWidth >= 760)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  Expanded(
                                    child: _buildWaterCard(context, goals),
                                  ),

                                  const SizedBox(width: 16),

                                  Expanded(
                                    child: _buildSleepCard(context, goals),
                                  ),
                                ],
                              )
                            else ...[
                              _buildWaterCard(context, goals),

                              const SizedBox(height: 16),

                              _buildSleepCard(context, goals),
                            ],

                            const SizedBox(height: 16),

                            _buildActivityCard(context, goals),

                            const SizedBox(height: 24),

                            _buildInformation(context),

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: _forest,

        borderRadius: BorderRadius.circular(24),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            width: 52,
            height: 52,

            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),

              borderRadius: BorderRadius.circular(16),
            ),

            child: const Icon(
              Icons.flag_outlined,

              color: Colors.white,

              size: 28,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Target harianmu',

            style: TextStyle(
              color: Colors.white,

              fontSize: 24,

              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Kelola target sesuai kebutuhan '
            'dan kemampuanmu.',

            style: TextStyle(
              color: Color(0xFFDCE5DF),

              fontSize: 14,

              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SECTION TITLE
  // ==========================================

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,

      style: Theme.of(context).textTheme.titleLarge
          ?.copyWith(fontWeight: FontWeight.w700),
    );
  }

  // ==========================================
  // WATER CARD
  // ==========================================

  Widget _buildWaterCard(BuildContext context, HealthGoalsData goals) {
    return _buildGoalCard(
      context: context,

      title: 'Hidrasi',

      description: 'Target konsumsi air',

      value: _formatNumber(goals.waterGoal),

      unit: 'ml',

      icon: Icons.water_drop_outlined,

      color: _blue,

      onEdit: () {
        WaterGoalDialog.show(context);
      },
    );
  }

  // ==========================================
  // SLEEP CARD
  // ==========================================

  Widget _buildSleepCard(BuildContext context, HealthGoalsData goals) {
    return _buildGoalCard(
      context: context,

      title: 'Durasi tidur',

      description: 'Target tidur harian',

      value: _formatNumber(goals.sleepGoal),

      unit: 'jam',

      icon: Icons.bedtime_outlined,

      color: _purple,

      onEdit: () {
        SleepGoalDialog.show(context);
      },
    );
  }

  // ==========================================
  // ACTIVITY CARD
  // ==========================================

  Widget _buildActivityCard(BuildContext context, HealthGoalsData goals) {
    return _buildGoalCard(
      context: context,

      title: 'Aktivitas fisik',

      description: 'Target langkah kaki',

      value: _formatNumber(goals.stepGoal),

      unit: 'langkah',

      icon: Icons.directions_walk_rounded,

      color: _gold,

      additionalContent: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const SizedBox(height: 16),

          const Divider(),

          const SizedBox(height: 12),

          Text(
            'Target durasi aktivitas',

            style: Theme.of(context).textTheme.bodySmall,
          ),

          const SizedBox(height: 6),

          _buildMetricValue(
            context: context,

            value: _formatNumber(goals.activityGoal),

            unit: 'menit',
          ),
        ],
      ),

      onEdit: () {
        ActivityGoalDialog.show(context);
      },
    );
  }

  // ==========================================
  // REUSABLE GOAL CARD
  // ==========================================

  Widget _buildGoalCard({
    required BuildContext context,

    required String title,

    required String description,

    required String value,

    required String unit,

    required IconData icon,

    required Color color,

    required VoidCallback onEdit,

    Widget? additionalContent,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: theme.colorScheme.surface,

        borderRadius: BorderRadius.circular(20),

        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,

                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),

                  borderRadius: BorderRadius.circular(14),
                ),

                child: Icon(icon, color: color, size: 25),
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

              IconButton(
                onPressed: onEdit,

                tooltip: 'Edit target $title',

                icon: Icon(
                  Icons.edit_outlined,

                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          _buildMetricValue(context: context, value: value, unit: unit),

          ?additionalContent,

          const SizedBox(height: 16),

          Align(
            alignment: Alignment.centerRight,

            child: TextButton(
              onPressed: onEdit,

              child: const Text('Ubah target'),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // METRIC VALUE
  // ==========================================

  Widget _buildMetricValue({
    required BuildContext context,

    required String value,

    required String unit,
  }) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: 6,

      crossAxisAlignment: WrapCrossAlignment.center,

      children: [
        Text(
          value,

          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,

            color: theme.colorScheme.primary,
          ),
        ),

        Text(
          unit,

          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // INFORMATION
  // ==========================================

  Widget _buildInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: _sage.withValues(alpha: 0.1),

        borderRadius: BorderRadius.circular(16),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.info_outline_rounded, size: 22, color: _sage),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              'Target kesehatan merupakan '
              'pengaturan pribadi untuk membantu '
              'pemantauan kebiasaan sehari-hari. '
              'Sesuaikan target dengan kebutuhan '
              'dan kondisi masing-masing. '
              'Target ini bukan rekomendasi medis.',

              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // NUMBER FORMAT
  // ==========================================

  String _formatNumber(num value) {
    final formatter = NumberFormat.decimalPattern('id_ID');

    formatter.maximumFractionDigits = 2;

    return formatter.format(value);
  }
}
