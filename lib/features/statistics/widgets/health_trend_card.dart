import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_card.dart';

import '../../../providers/health_provider.dart';

class HealthTrendCard extends ConsumerWidget {
  const HealthTrendCard({super.key});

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

    final recordsAsync = ref.watch(healthRecordsProvider);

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
                  Icons.monitor_weight_outlined,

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
                      'Perkembangan berat badan',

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

          recordsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),

            error: (error, stackTrace) =>
                const Text('Data berat badan belum dapat dimuat.'),

            data: (records) {
              final now = DateTime.now();

              final dates = List.generate(
                7,

                (index) => DateTime(now.year, now.month, now.day - 6 + index),
              );

              final dailyWeights = <DateTime, double?>{
                for (final date in dates) date: null,
              };

              // Data terbaru pada setiap hari.

              final sortedRecords = [...records]
                ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

              for (final record in sortedRecords) {
                final weight = record.weight;

                if (weight == null || !weight.isFinite || weight <= 0) {
                  continue;
                }

                final local = record.recordedAt.toLocal();

                final date = DateTime(local.year, local.month, local.day);

                if (dailyWeights.containsKey(date) &&
                    dailyWeights[date] == null) {
                  dailyWeights[date] = weight;
                }
              }

              final values = dates.map((date) => dailyWeights[date]).toList();

              final recordedValues = values.whereType<double>().toList();

              if (recordedValues.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),

                    child: Column(
                      children: [
                        const Icon(
                          Icons.show_chart_rounded,

                          color: _sage,

                          size: 40,
                        ),

                        const SizedBox(height: 12),

                        Text(
                          'Belum ada catatan berat badan '
                          'dalam 7 hari terakhir.',

                          textAlign: TextAlign.center,

                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                );
              }

              final minimum = recordedValues.reduce((a, b) => a < b ? a : b);

              final maximum = recordedValues.reduce((a, b) => a > b ? a : b);

              final range = maximum - minimum;

              final extra = range * 0.15 < 0.5 ? 0.5 : range * 0.15;

              final lower = minimum > extra ? minimum - extra : 0.0;

              final upper = maximum + extra;

              final latest = recordedValues.last;

              final difference = recordedValues.length > 1
                  ? latest - recordedValues.first
                  : null;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    '${latest.toStringAsFixed(1)} kg',

                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    difference == null
                        ? 'Satu hari tercatat'
                        : 'Perubahan tercatat: '
                              '${difference > 0 ? '+' : ''}'
                              '${difference.toStringAsFixed(1)} kg',

                    style: theme.textTheme.bodySmall,
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    height: 150,

                    child: Row(
                      children: [
                        SizedBox(
                          width: 44,

                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,

                            children: [
                              Text(
                                upper.toStringAsFixed(1),

                                style: theme.textTheme.labelSmall,
                              ),

                              Text(
                                ((upper + lower) / 2).toStringAsFixed(1),

                                style: theme.textTheme.labelSmall,
                              ),

                              Text(
                                lower.toStringAsFixed(1),

                                style: theme.textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: CustomPaint(
                            painter: _WeightTrendPainter(
                              values: values,

                              lower: lower,

                              upper: upper,

                              lineColor: _sage,

                              gridColor: theme.colorScheme.outlineVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  Padding(
                    padding: const EdgeInsets.only(left: 52),

                    child: Row(
                      children: dates.map((date) {
                        return Expanded(
                          child: Text(
                            _dayNames[date.weekday - 1],

                            textAlign: TextAlign.center,

                            style: theme.textTheme.labelSmall,
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Text(
                    '${recordedValues.length}/7 hari '
                    'memiliki catatan berat badan. '
                    'Grafik menggunakan pengukuran '
                    'terakhir pada setiap hari.',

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
}

// =====================================================
// WEIGHT TREND PAINTER
// =====================================================

class _WeightTrendPainter extends CustomPainter {
  final List<double?> values;

  final double lower;

  final double upper;

  final Color lineColor;

  final Color gridColor;

  _WeightTrendPainter({
    required this.values,
    required this.lower,
    required this.upper,
    required this.lineColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty ||
        size.width <= 0 ||
        size.height <= 0 ||
        upper <= lower) {
      return;
    }

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final pointPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    final path = Path();

    final points = <Offset>[];

    for (int i = 0; i <= 2; i++) {
      final y = size.height * i / 2;

      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    bool hasPrevious = false;

    for (int i = 0; i < values.length; i++) {
      final value = values[i];

      if (value == null) {
        hasPrevious = false;
        continue;
      }

      final x = size.width * (i + 0.5) / values.length;

      final normalized = (value - lower) / (upper - lower);

      final y = size.height * (1 - normalized.clamp(0.0, 1.0));

      final point = Offset(x, y.toDouble());

      points.add(point);

      if (hasPrevious) {
        path.lineTo(point.dx, point.dy);
      } else {
        path.moveTo(point.dx, point.dy);
      }

      hasPrevious = true;
    }

    canvas.drawPath(path, linePaint);

    for (final point in points) {
      canvas.drawCircle(point, 4.5, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightTrendPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.lower != lower ||
        oldDelegate.upper != upper ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor;
  }
}
