import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../providers/water_provider.dart';

class HydrationProgressCard extends ConsumerWidget {
  final VoidCallback? onEditGoal;

  const HydrationProgressCard({super.key, this.onEditGoal});

  static const Color _forest = Color(0xFF24473E);
  static const Color _sage = Color(0xFFA9C9B7);
  static const Color _softSage = Color(0xFFDCE6DF);

  String _formatNumber(int value) {
    return NumberFormat.decimalPattern('id_ID').format(value);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(waterLogsProvider);
    final goalSettings = ref.watch(waterGoalSettingsProvider);

    final total = ref.watch(todayWaterTotalProvider);
    final goal = ref.watch(waterGoalProvider);
    final progress = ref.watch(waterProgressProvider);
    final remaining = ref.watch(waterRemainingProvider);
    final percentage = ref.watch(waterPercentageProvider);
    final achieved = ref.watch(waterGoalAchievedProvider);

    final isLoading = logs.isLoading || goalSettings.isLoading;

    final hasError = logs.hasError || goalSettings.hasError;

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
          _buildHeader(context),

          const SizedBox(height: 24),

          if (isLoading)
            const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator(color: _sage)),
            )
          else if (hasError)
            _buildError(ref)
          else ...[
            _buildProgress(
              context,
              total: total,
              goal: goal,
              progress: progress,
              percentage: percentage,
            ),

            const SizedBox(height: 24),

            Divider(color: Colors.white.withValues(alpha: 0.15)),

            const SizedBox(height: 16),

            _buildStatistics(context, total: total, remaining: remaining),

            const SizedBox(height: 20),

            _buildMessage(context, achieved: achieved),
          ],
        ],
      ),
    );
  }

  // ===================================================
  // HEADER
  // ===================================================

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.water_drop_outlined,
            color: _softSage,
            size: 25,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hidrasi hari ini',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                'Pantau konsumsi air harianmu',
                style: theme.textTheme.bodySmall?.copyWith(color: _softSage),
              ),
            ],
          ),
        ),

        IconButton(
          onPressed: onEditGoal,
          tooltip: 'Ubah target konsumsi air',
          icon: const Icon(Icons.settings_outlined),
          color: _softSage,
          disabledColor: Colors.white38,
        ),
      ],
    );
  }

  // ===================================================
  // CIRCULAR PROGRESS
  // ===================================================

  Widget _buildProgress(
    BuildContext context, {
    required int total,
    required int goal,
    required double progress,
    required int percentage,
  }) {
    final theme = Theme.of(context);

    return Center(
      child: SizedBox(
        width: 200,
        height: 200,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 190,
              height: 190,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return CircularProgressIndicator(
                    value: value,
                    strokeWidth: 11,
                    strokeCap: StrokeCap.round,
                    backgroundColor: Colors.white.withValues(alpha: 0.13),
                    valueColor: const AlwaysStoppedAnimation<Color>(_sage),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.water_drop_rounded, color: _sage, size: 28),

                  const SizedBox(height: 8),

                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _formatNumber(total),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'dari ${_formatNumber(goal)} ml',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: _softSage,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '$percentage%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: _sage,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================================================
  // STATISTICS
  // ===================================================

  Widget _buildStatistics(
    BuildContext context, {
    required int total,
    required int remaining,
  }) {
    return Row(
      children: [
        Expanded(
          child: _buildStatisticItem(
            context,
            icon: Icons.water_drop_outlined,
            label: 'Sudah diminum',
            value: '${_formatNumber(total)} ml',
          ),
        ),

        Container(
          width: 1,
          height: 50,
          color: Colors.white.withValues(alpha: 0.15),
        ),

        const SizedBox(width: 16),

        Expanded(
          child: _buildStatisticItem(
            context,
            icon: Icons.flag_outlined,
            label: 'Sisa target',
            value: '${_formatNumber(remaining)} ml',
          ),
        ),
      ],
    );
  }

  Widget _buildStatisticItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _sage, size: 20),

        const SizedBox(height: 8),

        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: _softSage),
        ),

        const SizedBox(height: 4),

        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  // ===================================================
  // STATUS MESSAGE
  // ===================================================

  Widget _buildMessage(BuildContext context, {required bool achieved}) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            achieved
                ? Icons.check_circle_outline_rounded
                : Icons.info_outline_rounded,
            color: _sage,
            size: 22,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              achieved
                  ? 'Target hidrasi harianmu telah tercapai.'
                  : 'Catat konsumsi air secara berkala '
                        'sesuai kebutuhanmu.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: _softSage,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===================================================
  // ERROR STATE
  // ===================================================

  Widget _buildError(WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          const Icon(Icons.error_outline_rounded, color: _softSage, size: 36),

          const SizedBox(height: 12),

          const Text(
            'Data hidrasi belum dapat dimuat.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white),
          ),

          const SizedBox(height: 8),

          TextButton(
            onPressed: () {
              ref.invalidate(waterLogsProvider);
              ref.invalidate(waterGoalSettingsProvider);
            },
            child: const Text('Coba lagi', style: TextStyle(color: _sage)),
          ),
        ],
      ),
    );
  }
}
