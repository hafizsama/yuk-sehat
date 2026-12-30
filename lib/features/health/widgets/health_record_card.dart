import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../models/health_record.dart';

class HealthRecordCard extends StatelessWidget {
  final HealthRecord record;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const HealthRecordCard({
    super.key,
    required this.record,
    this.onEdit,
    this.onDelete,
  });

  String _formatNumber(num? value, {int decimals = 1}) {
    if (value == null) return '--';

    return value.toStringAsFixed(decimals);
  }

  String get _bloodPressure {
    final systolic = record.systolic;
    final diastolic = record.diastolic;

    if (systolic == null || diastolic == null) {
      return '--';
    }

    return '$systolic/$diastolic';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final date = DateFormat('dd/MM/yyyy').format(record.recordedAt);

    final time = DateFormat('HH:mm').format(record.recordedAt);

    final notes = record.notes?.trim() ?? '';

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.monitor_heart_outlined,
                  color: colors.primary,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Catatan kesehatan',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '$date • $time',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuButton<String>(
                tooltip: 'Opsi catatan',
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit?.call();
                  }

                  if (value == 'delete') {
                    onDelete?.call();
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    enabled: onEdit != null,
                    child: const Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 20),
                        SizedBox(width: 12),
                        Text('Edit catatan'),
                      ],
                    ),
                  ),

                  PopupMenuItem(
                    value: 'delete',
                    enabled: onDelete != null,
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: colors.error,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Hapus catatan',
                          style: TextStyle(color: colors.error),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),

          Divider(color: colors.outlineVariant),

          const SizedBox(height: 12),

          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 600 ? 3 : 2;

              const spacing = 12.0;

              final itemWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;

              final metrics = [
                _buildMetric(
                  context,
                  label: 'Berat badan',
                  value: _formatNumber(record.weight),
                  unit: 'kg',
                ),

                _buildMetric(
                  context,
                  label: 'Tinggi badan',
                  value: _formatNumber(record.height),
                  unit: 'cm',
                ),

                _buildMetric(
                  context,
                  label: 'Indeks massa tubuh',
                  value: _formatNumber(record.bmi),
                  unit: 'kg/m²',
                ),

                _buildMetric(
                  context,
                  label: 'Tekanan darah',
                  value: _bloodPressure,
                  unit: 'mmHg',
                ),

                _buildMetric(
                  context,
                  label: 'Detak jantung',
                  value: _formatNumber(record.heartRate, decimals: 0),
                  unit: 'bpm',
                ),

                _buildMetric(
                  context,
                  label: 'Suhu tubuh',
                  value: _formatNumber(record.temperature),
                  unit: '°C',
                ),
              ];

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: metrics.map((metric) {
                  return SizedBox(width: itemWidth, child: metric);
                }).toList(),
              );
            },
          ),

          if (notes.isNotEmpty) ...[
            const SizedBox(height: 18),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Catatan tambahan',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(notes, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetric(
    BuildContext context, {
    required String label,
    required String value,
    required String unit,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 8),

          Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),

              Text(unit, style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
