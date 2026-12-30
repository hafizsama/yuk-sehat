import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../providers/water_provider.dart';

class WaterWeeklyChart extends ConsumerWidget {
  const WaterWeeklyChart({super.key});

  static const Color _forest = Color(0xFF24473E);
  static const Color _sage = Color(0xFF789487);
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

  String _formatNumber(num value) {
    return NumberFormat.decimalPattern('id_ID').format(value);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weeklyAsync = ref.watch(weeklyWaterProvider);
    final goal = ref.watch(waterGoalProvider);

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),

          const SizedBox(height: 24),

          weeklyAsync.when(
            data: (data) {
              return _buildContent(context, data, goal);
            },
            loading: () => const SizedBox(
              height: 240,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stackTrace) {
              return _buildError(context, ref);
            },
          ),
        ],
      ),
    );
  }

  // ===================================================
  // HEADER
  // ===================================================

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final foreground = theme.brightness == Brightness.dark
        ? const Color(0xFFA9C9B7)
        : _forest;

    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: _sage.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(Icons.bar_chart_rounded, color: foreground, size: 26),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tren konsumsi air',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                '7 hari terakhir',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),

        Icon(
          Icons.calendar_month_outlined,
          color: colors.onSurfaceVariant,
          size: 22,
        ),
      ],
    );
  }

  // ===================================================
  // CONTENT
  // ===================================================

  Widget _buildContent(
    BuildContext context,
    Map<DateTime, int> data,
    int goal,
  ) {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);

    final entries = List.generate(7, (index) {
      final date = DateTime(today.year, today.month, today.day - (6 - index));

      return MapEntry(date, data[date] ?? 0);
    });

    final total = entries.fold<int>(0, (sum, entry) => sum + entry.value);

    final average = total / entries.length;

    final achievedDays = goal <= 0
        ? 0
        : entries.where((entry) => entry.value >= goal).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                title: 'Rata-rata harian',
                value: '${_formatNumber(average.round())} ml',
                icon: Icons.water_drop_outlined,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _buildStatCard(
                context,
                title: 'Target tercapai',
                value: '$achievedDays/7 hari',
                icon: Icons.flag_outlined,
              ),
            ),
          ],
        ),

        const SizedBox(height: 28),

        SizedBox(height: 220, child: _buildChart(context, entries, goal)),

        const SizedBox(height: 20),

        _buildLegend(context),

        const SizedBox(height: 20),

        _buildInsight(context, total: total, achievedDays: achievedDays),
      ],
    );
  }

  // ===================================================
  // STATISTIC CARD
  // ===================================================

  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final foreground = theme.brightness == Brightness.dark
        ? const Color(0xFFA9C9B7)
        : _forest;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground, size: 20),

          const SizedBox(height: 10),

          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 6),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===================================================
  // BAR CHART
  // ===================================================

  Widget _buildChart(
    BuildContext context,
    List<MapEntry<DateTime, int>> entries,
    int goal,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final isDark = theme.brightness == Brightness.dark;

    final highestValue = entries.fold<int>(
      0,
      (highest, entry) => math.max(highest, entry.value),
    );

    final reference = math.max(1000, math.max(highestValue, goal));

    final interval = reference <= 3000
        ? 1000.0
        : (reference / 3000).ceil() * 1000.0;

    final maxY = (reference * 1.15 / interval).ceil() * interval;

    return LayoutBuilder(
      builder: (context, constraints) {
        final barWidth = ((constraints.maxWidth - 48) / 12)
            .clamp(10.0, 32.0)
            .toDouble();

        return BarChart(
          BarChartData(
            minY: 0,
            maxY: maxY,

            alignment: BarChartAlignment.spaceAround,

            borderData: FlBorderData(show: false),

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
                  reservedSize: 40,
                  interval: interval,
                  getTitlesWidget: (value, meta) {
                    if (value % interval != 0) {
                      return const SizedBox.shrink();
                    }

                    final label = value == 0 ? '0' : '${value ~/ 1000}k';

                    return Text(
                      label,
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
                    final isToday = index == entries.length - 1;

                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        _dayNames[date.weekday - 1],
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                          fontWeight: isToday
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: isToday
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            extraLinesData: ExtraLinesData(
              horizontalLines: [
                if (goal > 0)
                  HorizontalLine(
                    y: goal.toDouble(),
                    color: _gold,
                    strokeWidth: 1.5,
                    dashArray: [6, 4],
                  ),
              ],
            ),

            barTouchData: BarTouchData(
              enabled: true,
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (group) => colors.inverseSurface,
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  final entry = entries[groupIndex];

                  final date = DateFormat('dd/MM').format(entry.key);

                  return BarTooltipItem(
                    '$date\n'
                    '${_formatNumber(entry.value)} ml',
                    TextStyle(
                      color: colors.onInverseSurface,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  );
                },
              ),
            ),

            barGroups: List.generate(entries.length, (index) {
              final entry = entries[index];

              final isToday = index == entries.length - 1;

              final achieved = goal > 0 && entry.value >= goal;

              final barColor = isToday
                  ? (isDark ? const Color(0xFFA9C9B7) : _forest)
                  : achieved
                  ? _sage
                  : _sage.withValues(alpha: 0.45);

              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: entry.value.toDouble(),
                    width: barWidth,
                    color: barColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6),
                    ),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: maxY,
                      color: colors.surfaceContainerHighest.withValues(
                        alpha: 0.35,
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        );
      },
    );
  }

  // ===================================================
  // LEGEND
  // ===================================================

  Widget _buildLegend(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 10,
      children: [
        _buildLegendItem(
          context,
          color: isDark ? const Color(0xFFA9C9B7) : _forest,
          label: 'Hari ini',
        ),

        _buildLegendItem(context, color: _sage, label: 'Konsumsi air'),

        _buildLegendItem(context, color: _gold, label: 'Target', isLine: true),
      ],
    );
  }

  Widget _buildLegendItem(
    BuildContext context, {
    required Color color,
    required String label,
    bool isLine = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isLine ? 18 : 10,
          height: isLine ? 2 : 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),

        const SizedBox(width: 6),

        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  // ===================================================
  // WEEKLY INSIGHT
  // ===================================================

  Widget _buildInsight(
    BuildContext context, {
    required int total,
    required int achievedDays,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final String message;

    if (total == 0) {
      message =
          'Belum ada catatan konsumsi air dalam '
          '7 hari terakhir. Mulai catat konsumsi '
          'air untuk melihat perkembanganmu.';
    } else if (achievedDays == 7) {
      message =
          'Target konsumsi air tercatat tercapai '
          'setiap hari dalam minggu ini.';
    } else if (achievedDays >= 4) {
      message =
          'Target konsumsi air tercapai selama '
          '$achievedDays dari 7 hari terakhir.';
    } else {
      message =
          'Terus pantau kebiasaan minum dan '
          'sesuaikan konsumsi air dengan '
          'kebutuhan tubuhmu.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _sage.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.insights_rounded, color: _sage, size: 22),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.6,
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

  Widget _buildError(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return SizedBox(
      width: double.infinity,
      height: 220,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 36,
            color: theme.colorScheme.error,
          ),

          const SizedBox(height: 12),

          const Text(
            'Gagal memuat grafik konsumsi air.',
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          TextButton(
            onPressed: () {
              ref.invalidate(weeklyWaterProvider);
            },
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }
}
