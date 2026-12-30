import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_card.dart';

import '../../../providers/activity_provider.dart';

class ActivitySummaryCard extends ConsumerWidget {
  const ActivitySummaryCard({super.key});

  static const Color _sage = Color(0xFF789487);
  static const Color _gold = Color(0xFFB58A42);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    final logsAsync = ref.watch(activityLogsProvider);

    final goalAsync = ref.watch(activityGoalSettingsProvider);

    final minutes = ref.watch(activityTodayMinutesProvider);

    final count = ref.watch(activityTodayCountProvider);

    final goal = ref.watch(activityMinutesGoalProvider);

    final progress = ref.watch(activityMinutesProgressProvider);

    final achieved = goal > 0 && minutes >= goal;

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Ringkasan hari ini',

            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 20),

          if (logsAsync.isLoading || goalAsync.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),

                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (logsAsync.hasError || goalAsync.hasError)
            const Text('Ringkasan aktivitas belum dapat dimuat.')
          else ...[
            LayoutBuilder(
              builder: (context, constraints) {
                final durationMetric = _buildMetric(
                  context: context,

                  label: 'Durasi aktivitas',

                  value: count > 0 ? minutes.toString() : '--',

                  unit: 'menit',

                  icon: Icons.timer_outlined,

                  color: _sage,
                );

                final countMetric = _buildMetric(
                  context: context,

                  label: 'Jumlah aktivitas',

                  value: count.toString(),

                  unit: 'sesi',

                  icon: Icons.directions_run_rounded,

                  color: _gold,
                );

                if (constraints.maxWidth >= 260) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Expanded(child: durationMetric),

                      const SizedBox(width: 12),

                      Expanded(child: countMetric),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    durationMetric,

                    const SizedBox(height: 12),

                    countMetric,
                  ],
                );
              },
            ),

            const SizedBox(height: 20),

            const Divider(),

            const SizedBox(height: 12),

            Text(
              'Target durasi aktivitas',

              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 6,

              crossAxisAlignment: WrapCrossAlignment.center,

              children: [
                Text(
                  count > 0 ? minutes.toString() : '--',

                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                Text(
                  '/ $goal menit',

                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            ClipRRect(
              borderRadius: BorderRadius.circular(20),

              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: _sage,

                backgroundColor: _sage.withValues(alpha: 0.12),
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Icon(
                  achieved
                      ? Icons.check_circle_outline_rounded
                      : Icons.access_time_rounded,

                  color: _sage,

                  size: 18,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    count == 0
                        ? 'Belum ada aktivitas hari ini'
                        : achieved
                        ? 'Target pribadi tercapai'
                        : 'Selisih dari target: '
                              '${goal - minutes} menit',

                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // =====================================================
  // METRIC ITEM
  // =====================================================

  Widget _buildMetric({
    required BuildContext context,

    required String label,

    required String value,

    required String unit,

    required IconData icon,

    required Color color,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),

        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(icon, color: color, size: 26),

          const SizedBox(height: 14),

          Text(
            label,

            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 8),

          Wrap(
            spacing: 5,

            crossAxisAlignment: WrapCrossAlignment.center,

            children: [
              Text(
                value,

                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),

              Text(unit, style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
