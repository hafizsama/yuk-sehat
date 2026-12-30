import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../providers/mood_provider.dart';

class MoodWeeklyChart extends ConsumerWidget {
  const MoodWeeklyChart({super.key});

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

    final weeklyAsync = ref.watch(weeklyMoodProvider);

    final average = ref.watch(weeklyMoodAverageProvider);

    final recordedDays = ref.watch(weeklyMoodRecordedDaysProvider);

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
                      'Tren suasana hati',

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
              padding: EdgeInsets.all(30),

              child: Center(child: CircularProgressIndicator()),
            ),

            error: (error, stackTrace) =>
                const Center(child: Text('Grafik belum dapat dimuat.')),

            data: (weekly) {
              final entries = weekly.entries.toList()
                ..sort((a, b) => a.key.compareTo(b.key));

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  if (recordedDays == 0)
                    Text(
                      'Belum ada catatan dalam 7 hari terakhir.',

                      style: theme.textTheme.bodySmall,
                    ),

                  const SizedBox(height: 12),

                  SizedBox(
                    height: 178,

                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,

                      children: [
                        for (final entry in entries)
                          Expanded(
                            child: _buildBar(context, entry.key, entry.value),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Divider(),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _buildMetric(
                          context,
                          'Rata-rata harian',
                          average == null
                              ? '--'
                              : '${average.toStringAsFixed(1)}/5',
                        ),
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

                  const SizedBox(height: 16),

                  Text(
                    'Grafik menggunakan skala 1–5 '
                    'berdasarkan catatan pribadimu. '
                    'Tanda — berarti belum ada catatan.',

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
  // BAR ITEM
  // =====================================================

  Widget _buildBar(BuildContext context, DateTime date, double? value) {
    final theme = Theme.of(context);

    final dayName = _dayNames[date.weekday - 1];

    final fraction = value == null
        ? 0.0
        : (value / 5).clamp(0.0, 1.0).toDouble();

    final formattedValue = value == null ? '—' : value.toStringAsFixed(1);

    final isToday = DateUtils.isSameDay(date, DateTime.now());

    return Semantics(
      label:
          '${DateFormat('dd/MM/yyyy').format(date)}: '
          '${value == null ? 'belum ada catatan' : '$formattedValue dari 5'}',

      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),

          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,

                child: Text(
                  formattedValue,

                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 38),

                  child: Container(
                    width: double.infinity,

                    decoration: BoxDecoration(
                      color: _sage.withValues(alpha: 0.10),

                      borderRadius: BorderRadius.circular(8),
                    ),

                    child: value == null
                        ? null
                        : FractionallySizedBox(
                            alignment: Alignment.bottomCenter,

                            heightFactor: fraction,

                            widthFactor: 1,

                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: isToday ? _forest : _sage,

                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                dayName,

                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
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
