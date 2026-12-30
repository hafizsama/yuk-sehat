import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/health_metric_card.dart';
import '../../../models/health_record.dart';

class HealthSummaryCard extends StatelessWidget {
  final HealthRecord? record;

  const HealthSummaryCard({super.key, required this.record});

  String _formatNumber(num? value, {int decimals = 1}) {
    if (value == null) return '--';

    return value.toStringAsFixed(decimals);
  }

  String get _bloodPressure {
    final systolic = record?.systolic;
    final diastolic = record?.diastolic;

    if (systolic == null || diastolic == null) {
      return '--';
    }

    return '$systolic/$diastolic';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final metrics = <Widget>[
      HealthMetricCard(
        title: 'Berat badan',
        value: _formatNumber(record?.weight),
        unit: 'kg',
        icon: Icons.monitor_weight_outlined,
        color: const Color(0xFF527D65),
        subtitle: 'Pengukuran terakhir',
      ),

      HealthMetricCard(
        title: 'Tinggi badan',
        value: _formatNumber(record?.height),
        unit: 'cm',
        icon: Icons.height,
        color: const Color(0xFF527DA5),
        subtitle: 'Pengukuran terakhir',
      ),

      HealthMetricCard(
        title: 'Tekanan darah',
        value: _bloodPressure,
        unit: 'mmHg',
        icon: Icons.bloodtype_outlined,
        color: const Color(0xFFB85C5C),
        subtitle: 'Sistolik / Diastolik',
      ),

      HealthMetricCard(
        title: 'Detak jantung',
        value: _formatNumber(record?.heartRate, decimals: 0),
        unit: 'bpm',
        icon: Icons.favorite_border,
        color: const Color(0xFFB87575),
        subtitle: 'Denyut per menit',
      ),

      HealthMetricCard(
        title: 'Suhu tubuh',
        value: _formatNumber(record?.temperature),
        unit: '°C',
        icon: Icons.thermostat_outlined,
        color: const Color(0xFFB58A42),
        subtitle: 'Pengukuran terakhir',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ringkasan kesehatan',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          record == null
              ? 'Belum ada catatan kesehatan.'
              : 'Data dari catatan kesehatan terakhirmu.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: 16),

        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            final int columns;

            if (width >= 1000) {
              columns = 5;
            } else if (width >= 600) {
              columns = 3;
            } else if (width >= 320) {
              columns = 2;
            } else {
              columns = 1;
            }

            const spacing = 12.0;

            final itemWidth = (width - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: metrics.map((metric) {
                return SizedBox(width: itemWidth, child: metric);
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
