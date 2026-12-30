import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/sleep_provider.dart';

class SleepProgressCard extends ConsumerWidget {
  final VoidCallback? onEditGoal;

  const SleepProgressCard({super.key, this.onEditGoal});

  static const Color _forest = Color(0xFF24473E);
  static const Color _sage = Color(0xFFA9C9B7);
  static const Color _softSage = Color(0xFFDCE6DF);

  String _formatDuration(double hours) {
    final totalMinutes = (hours * 60).round();

    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;

    if (h == 0) {
      return '$m menit';
    }

    if (m == 0) {
      return '$h jam';
    }

    return '$h jam $m menit';
  }

  String _formatGoal(double goal) {
    if (goal == goal.roundToDouble()) {
      return goal.toStringAsFixed(0);
    }

    return goal.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final sleepAsync = ref.watch(todaySleepHoursProvider);

    final goalAsync = ref.watch(sleepGoalSettingsProvider);

    final sleepHours = sleepAsync.asData?.value ?? 0.0;

    final goal = ref.watch(sleepGoalProvider);

    final progress = ref.watch(sleepProgressProvider);

    final remaining = ref.watch(sleepRemainingProvider);

    final achieved = ref.watch(sleepGoalAchievedProvider);

    final percentage = (progress * 100).round();

    final isLoading = sleepAsync.isLoading || goalAsync.isLoading;

    final hasError = sleepAsync.hasError || goalAsync.hasError;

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
          // Header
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
                  Icons.bedtime_outlined,
                  color: _softSage,
                  size: 26,
                ),
              ),

              const SizedBox(width: 14),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tidur hari ini',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(height: 4),

                    Text(
                      'Target tidur pribadi',
                      style: TextStyle(color: _softSage, fontSize: 12),
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: isLoading || hasError ? null : onEditGoal,
                tooltip: 'Ubah target tidur',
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
              'Data tidur belum dapat dimuat.',
              style: TextStyle(color: _softSage),
            )
          else ...[
            // Durasi tidur
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  sleepHours > 0
                      ? _formatDuration(sleepHours)
                      : 'Belum tercatat',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                Text(
                  '/ ${_formatGoal(goal)} jam',
                  style: const TextStyle(color: _softSage, fontSize: 14),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Progress bar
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
                  '$percentage%',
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
                      : Icons.access_time_rounded,
                  color: _sage,
                  size: 20,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    achieved
                        ? 'Target tidur pribadi tercapai'
                        : sleepHours <= 0
                        ? 'Belum ada catatan tidur hari ini'
                        : 'Selisih dari target: '
                              '${_formatDuration(remaining)}',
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
