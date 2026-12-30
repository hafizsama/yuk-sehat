import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../providers/activity_provider.dart';

class ActivityProgressCard extends ConsumerWidget {
  final VoidCallback? onEditGoal;

  const ActivityProgressCard({super.key, this.onEditGoal});

  static const Color _forest = Color(0xFF24473E);
  static const Color _sage = Color(0xFFA9C9B7);
  static const Color _softSage = Color(0xFFDCE6DF);

  String _formatNumber(int value) {
    return NumberFormat.decimalPattern('id_ID').format(value);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final logsAsync = ref.watch(activityLogsProvider);

    final goalAsync = ref.watch(activityGoalSettingsProvider);

    final todayActivities = ref.watch(todayActivitiesProvider);

    final steps = ref.watch(activityTodayStepsProvider);

    final goal = ref.watch(activityStepGoalProvider);

    final progress = ref.watch(activityStepProgressProvider);

    final hasStepData = todayActivities.any(
      (activity) => activity.steps != null,
    );

    final percentage = (progress * 100).round();

    final remaining = goal > steps ? goal - steps : 0;

    final achieved = hasStepData && goal > 0 && steps >= goal;

    final isLoading = logsAsync.isLoading || goalAsync.isLoading;

    final hasError = logsAsync.hasError || goalAsync.hasError;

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
          // HEADER

          Row(
            children: [
              Container(
                width: 48,
                height: 48,

                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),

                child: const Icon(
                  Icons.directions_walk_rounded,
                  color: _softSage,
                  size: 28,
                ),
              ),

              const SizedBox(width: 14),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      'Langkah hari ini',

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(height: 4),

                    Text(
                      'Pencatatan aktivitas harian',

                      style: TextStyle(color: _softSage, fontSize: 12),
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: isLoading || hasError ? null : onEditGoal,

                tooltip: 'Ubah target aktivitas',

                color: Colors.white,

                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),

          const SizedBox(height: 24),

          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),

                child: CircularProgressIndicator(
                  color: _softSage,
                  strokeWidth: 2,
                ),
              ),
            )
          else if (hasError)
            const Text(
              'Data aktivitas belum dapat dimuat.',

              style: TextStyle(color: _softSage),
            )
          else ...[
            // STEP VALUE

            Wrap(
              spacing: 8,
              runSpacing: 6,

              crossAxisAlignment: WrapCrossAlignment.center,

              children: [
                Text(
                  hasStepData ? _formatNumber(steps) : '--',

                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                Text(
                  '/ ${_formatNumber(goal)} langkah',

                  style: const TextStyle(color: _softSage, fontSize: 14),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // PROGRESS BAR
            ClipRRect(
              borderRadius: BorderRadius.circular(20),

              child: LinearProgressIndicator(
                value: progress,
                minHeight: 9,
                color: _sage,

                backgroundColor: Colors.white.withValues(alpha: 0.15),
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Progres target',

                    style: TextStyle(color: _softSage, fontSize: 13),
                  ),
                ),

                Text(
                  hasStepData ? '$percentage%' : '--',

                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Divider(color: Colors.white.withValues(alpha: 0.15)),

            const SizedBox(height: 8),

            Row(
              children: [
                Icon(
                  achieved
                      ? Icons.check_circle_outline_rounded
                      : Icons.flag_outlined,

                  color: _sage,
                  size: 20,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    !hasStepData
                        ? 'Belum ada langkah yang tercatat hari ini'
                        : achieved
                        ? 'Target langkah pribadi tercapai'
                        : 'Selisih dari target: '
                              '${_formatNumber(remaining)} langkah',

                    style: const TextStyle(color: _softSage, fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
