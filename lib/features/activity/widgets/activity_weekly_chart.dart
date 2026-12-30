import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../providers/activity_provider.dart';

class ActivityWeeklyChart extends ConsumerStatefulWidget {
  const ActivityWeeklyChart({super.key});

  @override
  ConsumerState<ActivityWeeklyChart> createState() =>
      _ActivityWeeklyChartState();
}

class _ActivityWeeklyChartState extends ConsumerState<ActivityWeeklyChart> {
  bool _showSteps = false;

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

  String _formatNumber(num value) {
    return NumberFormat.decimalPattern('id_ID').format(value);
  }

  String get _unit => _showSteps ? 'langkah' : 'menit';

  // =====================================================
  // BUILD SCREEN
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final weeklyAsync = _showSteps
        ? ref.watch(weeklyActivityStepsProvider)
        : ref.watch(weeklyActivityMinutesProvider);

    final goalSettings = ref.watch(activityGoalSettingsProvider).asData?.value;

    final goal = _showSteps
        ? goalSettings?.stepGoal
        : goalSettings?.minutesGoal;

    final activityLogs = ref.watch(activityLogsProvider).asData?.value ?? [];

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          _buildHeader(context),

          const SizedBox(height: 20),

          _buildMetricSelector(),

          const SizedBox(height: 24),

          weeklyAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(28),

                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),

            error: (error, stackTrace) => Column(
              children: [
                const Text('Grafik aktivitas belum dapat dimuat.'),

                const SizedBox(height: 12),

                TextButton.icon(
                  onPressed: () {
                    if (_showSteps) {
                      ref.invalidate(weeklyActivityStepsProvider);
                    } else {
                      ref.invalidate(weeklyActivityMinutesProvider);
                    }
                  },

                  icon: const Icon(Icons.refresh_rounded),

                  label: const Text('Coba lagi'),
                ),
              ],
            ),

            data: (data) {
              final entries = data.entries.toList()
                ..sort((a, b) => a.key.compareTo(b.key));

              final total = entries.fold<int>(
                0,
                (sum, entry) => sum + entry.value,
              );

              final hasData = activityLogs.any((activity) {
                final recordedAt = activity.recordedAt.toLocal();

                final date = DateTime(
                  recordedAt.year,
                  recordedAt.month,
                  recordedAt.day,
                );

                return data.containsKey(date) &&
                    (!_showSteps || activity.steps != null);
              });

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    'Total mingguan',

                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Wrap(
                    spacing: 6,

                    crossAxisAlignment: WrapCrossAlignment.center,

                    children: [
                      Text(
                        hasData ? _formatNumber(total) : '--',

                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      Text(_unit, style: theme.textTheme.bodyMedium),
                    ],
                  ),

                  const SizedBox(height: 24),

                  if (entries.isNotEmpty) _buildChart(context, entries, goal),

                  const SizedBox(height: 18),

                  _buildLegend(context, showGoal: goal != null && goal > 0),

                  const SizedBox(height: 12),

                  Text(
                    hasData
                        ? 'Hari tanpa data tidak memiliki batang.'
                        : 'Belum ada data $_unit yang tercatat.',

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
                'Aktivitas mingguan',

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
  // METRIC SELECTOR
  // =====================================================

  Widget _buildMetricSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,

      children: [
        ChoiceChip(
          label: const Text('Durasi'),

          selected: !_showSteps,

          onSelected: (_) {
            setState(() {
              _showSteps = false;
            });
          },
        ),

        ChoiceChip(
          label: const Text('Langkah'),

          selected: _showSteps,

          onSelected: (_) {
            setState(() {
              _showSteps = true;
            });
          },
        ),
      ],
    );
  }

  // =====================================================
  // BUILD CHART
  // =====================================================

  Widget _buildChart(
    BuildContext context,
    List<MapEntry<DateTime, int>> entries,
    int? goal,
  ) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    final highest = entries.fold<int>(
      0,

      (maxValue, entry) => math.max(maxValue, entry.value),
    );

    final reference = math.max(
      _showSteps ? 1000.0 : 30.0,

      math.max(highest.toDouble(), (goal ?? 0).toDouble()),
    );

    final scale = _showSteps ? 500.0 : 5.0;

    final interval = math.max(
      scale,

      (reference / (4 * scale)).ceilToDouble() * scale,
    );

    final maxY = ((reference / interval).ceilToDouble() + 1) * interval;

    final now = DateTime.now();

    return SizedBox(
      height: 230,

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
                      y: goal.toDouble(),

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

                    reservedSize: 42,

                    interval: interval,

                    getTitlesWidget: (value, meta) {
                      final label = _showSteps
                          ? NumberFormat.compact(locale: 'id_ID').format(value)
                          : value.toStringAsFixed(0);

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
                      '${_formatNumber(entry.value)} $_unit tercatat',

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
                    date.year == now.year &&
                    date.month == now.month &&
                    date.day == now.day;

                final color = isToday
                    ? theme.brightness == Brightness.dark
                          ? const Color(0xFF789487)
                          : _forest
                    : _sage;

                return BarChartGroupData(
                  x: index,

                  barRods: [
                    BarChartRodData(
                      toY: entry.value.toDouble(),

                      width: barWidth,

                      color: color,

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
      spacing: 16,

      runSpacing: 10,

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

            Text(
              _showSteps ? 'Jumlah langkah' : 'Durasi aktivitas',

              style: theme.textTheme.bodySmall,
            ),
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
