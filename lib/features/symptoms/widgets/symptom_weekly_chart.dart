import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_card.dart';

import '../../../providers/symptom_provider.dart';

class SymptomWeeklyChart extends ConsumerWidget {
  const SymptomWeeklyChart({super.key});

  static const Color _forest = Color(0xFF24473E);

  static const Color _sage = Color(0xFF789487);

  static const List<String> _dayNames = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final weeklyAsync = ref.watch(weeklySymptomsProvider);

    final total = ref.watch(weeklySymptomTotalProvider);

    final recordedDays = ref.watch(weeklySymptomRecordedDaysProvider);

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,

                decoration: BoxDecoration(
                  color: _sage.withValues(alpha: 0.12),

                  borderRadius: BorderRadius.circular(14),
                ),

                child: const Icon(
                  Icons.bar_chart_rounded,
                  color: _sage,
                  size: 25,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      'Tren pencatatan gejala',

                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text('7 hari terakhir', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          weeklyAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(28),

              child: Center(child: CircularProgressIndicator()),
            ),

            error: (error, stackTrace) =>
                const Center(child: Text('Grafik belum dapat dimuat.')),

            data: (weekly) {
              final entries = weekly.entries.toList()
                ..sort((a, b) => a.key.compareTo(b.key));

              final maxCount = weekly.values.fold<int>(
                1,

                (maximum, count) => count > maximum ? count : maximum,
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  if (total == 0) ...[
                    Text(
                      'Belum ada catatan dalam 7 hari terakhir.',

                      style: theme.textTheme.bodySmall,
                    ),

                    const SizedBox(height: 16),
                  ],

                  for (final entry in entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),

                      child: _buildDayBar(
                        context,
                        date: entry.key,
                        count: entry.value,
                        maxCount: maxCount,
                      ),
                    ),

                  const Divider(),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: _buildMetric(context, 'Total catatan', '$total'),
                      ),

                      Expanded(
                        child: _buildMetric(
                          context,

                          'Hari tercatat',

                          '$recordedDays/7',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Text(
                    'Nilai 0 berarti tidak ada catatan '
                    'pada hari tersebut, bukan kepastian '
                    'bahwa tidak ada gejala.',

                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // =====================================================
  // DAILY BAR
  // =====================================================

  Widget _buildDayBar(
    BuildContext context, {
    required DateTime date,
    required int count,
    required int maxCount,
  }) {
    final theme = Theme.of(context);

    final dayName = _dayNames[date.weekday - 1];

    final isToday = DateUtils.isSameDay(date, DateTime.now());

    final progress = maxCount <= 0
        ? 0.0
        : (count / maxCount).clamp(0.0, 1.0).toDouble();

    return Row(
      children: [
        SizedBox(
          width: 42,

          child: Text(
            dayName,

            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),

        const SizedBox(width: 8),

        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),

            child: LinearProgressIndicator(
              value: progress,

              minHeight: 15,

              backgroundColor: _sage.withValues(alpha: 0.12),

              color: isToday ? _forest : _sage,

              semanticsLabel: '$dayName ${date.day}/${date.month}',

              semanticsValue: '$count catatan',
            ),
          ),
        ),

        const SizedBox(width: 12),

        SizedBox(
          width: 42,

          child: Text(
            '$count',

            textAlign: TextAlign.right,

            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // =====================================================
  // SUMMARY METRIC
  // =====================================================

  Widget _buildMetric(BuildContext context, String label, String value) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(label, style: theme.textTheme.bodySmall),

        const SizedBox(height: 6),

        Text(
          value,

          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
