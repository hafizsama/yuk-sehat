import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';

import '../../../providers/statistics_provider.dart';

class StatisticsSummaryCard extends ConsumerWidget {
  const StatisticsSummaryCard({super.key});

  static const Color _blue = Color(0xFF638C9C);

  static const Color _purple = Color(0xFF8982A5);

  static const Color _sage = Color(0xFF789487);

  static const Color _orange = Color(0xFFB28A63);

  String _formatValue(double? value, {int decimals = 0}) {
    if (value == null) {
      return '--';
    }

    final formatter = NumberFormat.decimalPatternDigits(
      locale: 'id_ID',

      decimalDigits: decimals,
    );

    return formatter.format(value);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final statisticsAsync = ref.watch(statisticsProvider);

    return statisticsAsync.when(
      loading: () => const AppCard(
        child: Padding(
          padding: EdgeInsets.all(28),

          child: Center(child: CircularProgressIndicator()),
        ),
      ),

      error: (error, stackTrace) => AppCard(
        child: Column(
          children: [
            const Icon(Icons.error_outline_rounded, size: 36),

            const SizedBox(height: 12),

            const Text(
              'Ringkasan statistik belum dapat dimuat.',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 10),

            TextButton.icon(
              onPressed: () {
                ref.invalidate(statisticsProvider);
              },

              icon: const Icon(Icons.refresh_rounded),

              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),

      data: (data) {
        final start = DateFormat('dd/MM').format(data.periodStart);

        final end = DateFormat('dd/MM/yyyy').format(data.periodEnd);

        final cards = [
          _buildMetricCard(
            context,

            title: 'Konsumsi air',

            value: _formatValue(data.water.average),

            unit: 'ml',

            recordedDays: data.water.recordedDays,

            icon: Icons.water_drop_outlined,

            color: _blue,
          ),

          _buildMetricCard(
            context,

            title: 'Durasi tidur',

            value: _formatValue(data.sleep.average, decimals: 1),

            unit: 'jam',

            recordedDays: data.sleep.recordedDays,

            icon: Icons.bedtime_outlined,

            color: _purple,
          ),

          _buildMetricCard(
            context,

            title: 'Langkah kaki',

            value: _formatValue(data.steps.average),

            unit: 'langkah',

            recordedDays: data.steps.recordedDays,

            icon: Icons.directions_walk_rounded,

            color: _sage,
          ),

          _buildMetricCard(
            context,

            title: 'Aktivitas fisik',

            value: _formatValue(data.activity.average, decimals: 1),

            unit: 'menit',

            recordedDays: data.activity.recordedDays,

            icon: Icons.fitness_center_rounded,

            color: _orange,
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              'Ringkasan mingguan',

              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 6),

            Text('$start – $end', style: theme.textTheme.bodySmall),

            const SizedBox(height: 16),

            LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 12.0;

                final columns = constraints.maxWidth >= 760
                    ? 4
                    : constraints.maxWidth >= 300
                    ? 2
                    : 1;

                final cardWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;

                return Wrap(
                  spacing: spacing,

                  runSpacing: spacing,

                  children: cards.map((card) {
                    return SizedBox(width: cardWidth, child: card);
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 12),

            Text(
              'Rata-rata berdasarkan hari yang memiliki '
              'catatan selama 7 hari terakhir.',

              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );
      },
    );
  }

  // =====================================================
  // METRIC CARD
  // =====================================================

  Widget _buildMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required String unit,
    required int recordedDays,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(16),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            width: 42,
            height: 42,

            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),

              borderRadius: BorderRadius.circular(14),
            ),

            child: Icon(icon, color: color, size: 22),
          ),

          const SizedBox(height: 14),

          Text(title, style: theme.textTheme.bodyMedium),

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

              if (value != '--') Text(unit, style: theme.textTheme.bodySmall),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            '$recordedDays/7 hari tercatat',

            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
