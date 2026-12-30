import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../providers/sleep_provider.dart';

class SleepWeeklyChart extends ConsumerWidget {
  const SleepWeeklyChart({super.key});

  static const Color _forest = Color(0xFF24473E);
  static const Color _sage = Color(0xFFA9C9B7);
  static const Color _gold = Color(0xFFB58A42);

  static const List<String> _dayNames = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  String _formatDuration(double hours) {
    final minutes = (hours * 60).round();

    final h = minutes ~/ 60;
    final m = minutes % 60;

    if (h == 0) {
      return '$m menit';
    }

    if (m == 0) {
      return '$h jam';
    }

    return '$h jam $m menit';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final weeklyAsync = ref.watch(weeklySleepProvider);

    final average = ref.watch(weeklySleepAverageProvider);

    final goal = ref.watch(sleepGoalSettingsProvider).asData?.value;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),

          const SizedBox(height: 24),

          weeklyAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),

            error: (error, stackTrace) => Column(
              children: [
                const Text('Grafik tidur belum dapat dimuat.'),

                const SizedBox(height: 12),

                TextButton.icon(
                  onPressed: () {
                    ref.invalidate(weeklySleepProvider);
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Coba lagi'),
                ),
              ],
            ),

            data: (data) {
              final entries = data.entries.toList()
                ..sort((a, b) => a.key.compareTo(b.key));

              final hasData = entries.any((entry) => entry.value > 0);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rata-rata hari tercatat',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    hasData ? _formatDuration(average) : '--',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 26),

                  if (entries.isNotEmpty) _buildChart(context, entries, goal),

                  const SizedBox(height: 20),

                  _buildLegend(context, showGoal: goal != null && goal > 0),

                  const SizedBox(height: 16),

                  Text(
                    hasData
                        ? 'Hari tanpa catatan tidak memiliki batang.'
                        : 'Belum ada catatan tidur dalam 7 hari terakhir.',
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
  // HEADER
  // =====================================================

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _sage.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.bar_chart_rounded,
            color: Color(0xFF789487),
            size: 25,
          ),
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tren tidur mingguan',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                '7 hari terakhir',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =====================================================
  // BAR CHART
  // =====================================================

  Widget _buildChart(
    BuildContext context,
    List<MapEntry<DateTime, double>> entries,
    double? goal,
  ) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    final highest = entries.fold<double>(
      0.0,
      (maxValue, entry) => math.max(maxValue, entry.value),
    );

    final reference = math.max(8.0, math.max(highest, goal ?? 0.0));

    final interval = math.max(2.0, (reference / 4).ceilToDouble());

    final maxY = ((reference / interval).ceil() + 1) * interval;

    final today = DateTime.now();

    return SizedBox(
      height: 220,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final barWidth = (constraints.maxWidth / 15)
              .clamp(8.0, 30.0)
              .toDouble();

          return BarChart(
            BarChartData(
              minY: 0,
              maxY: maxY,

              alignment: BarChartAlignment.spaceAround,

              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: interval,

                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: colors.outlineVariant,
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  );
                },
              ),

              borderData: FlBorderData(show: false),

              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  if (goal != null && goal > 0)
                    HorizontalLine(
                      y: goal,
                      color: _gold,
                      strokeWidth: 1.5,
                      dashArray: [5, 5],
                    ),
                ],
              ),

              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),

                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),

                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 38,
                    interval: interval,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        '${value.toStringAsFixed(0)}j',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                          color: colors.onSurfaceVariant,
                        ),
                      );
                    },
                  ),
                ),

                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 32,
                    interval: 1,

                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();

                      if (index < 0 || index >= entries.length) {
                        return const SizedBox.shrink();
                      }

                      final date = entries[index].key;

                      return Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          _dayNames[date.weekday - 1],
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 10,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              barTouchData: BarTouchData(
                enabled: true,

                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final entry = entries[group.x];

                    final date = DateFormat('dd/MM/yyyy').format(entry.key);

                    return BarTooltipItem(
                      '$date\n'
                      '${entry.value > 0 ? _formatDuration(entry.value) : 'Belum tercatat'}',
                      const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  },
                ),
              ),

              barGroups: List.generate(entries.length, (index) {
                final entry = entries[index];

                final date = entry.key;

                final isToday =
                    date.year == today.year &&
                    date.month == today.month &&
                    date.day == today.day;

                final barColor = isToday
                    ? theme.brightness == Brightness.dark
                          ? const Color(0xFF789487)
                          : _forest
                    : _sage;

                return BarChartGroupData(
                  x: index,

                  barRods: [
                    BarChartRodData(
                      toY: entry.value,
                      width: barWidth,
                      color: barColor,

                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                    ),
                  ],
                );
              }),
            ),
          );
        },
      ),
    );
  }

  // =====================================================
  // LEGEND
  // =====================================================

  Widget _buildLegend(BuildContext context, {required bool showGoal}) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: 20,
      runSpacing: 12,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _sage,
                borderRadius: BorderRadius.circular(3),
              ),
            ),

            const SizedBox(width: 8),

            Text('Durasi tidur', style: theme.textTheme.bodySmall),
          ],
        ),

        if (showGoal)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 18, height: 2, color: _gold),

              const SizedBox(width: 8),

              Text('Target pribadi', style: theme.textTheme.bodySmall),
            ],
          ),
      ],
    );
  }
}
