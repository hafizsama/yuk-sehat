import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';

import '../../../models/symptom_log.dart';
import '../../../providers/symptom_provider.dart';

import 'symptom_summary_card.dart';

class SymptomHistoryCard extends StatelessWidget {
  final List<SymptomLog> logs;

  final ValueChanged<SymptomLog> onEdit;

  final ValueChanged<SymptomLog> onDelete;

  final bool isBusy;

  const SymptomHistoryCard({
    super.key,
    required this.logs,
    required this.onEdit,
    required this.onDelete,
    this.isBusy = false,
  });

  static const Color _sage = Color(0xFF789487);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final sortedLogs = [...logs]
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Riwayat gejala',

                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              Text('${logs.length} catatan', style: theme.textTheme.bodySmall),
            ],
          ),

          const SizedBox(height: 20),

          if (sortedLogs.isEmpty)
            _buildEmptyState(context)
          else
            for (int i = 0; i < sortedLogs.length; i++) ...[
              _buildSymptomItem(context, sortedLogs[i]),

              if (i < sortedLogs.length - 1) const Divider(height: 28),
            ],
        ],
      ),
    );
  }

  // =====================================================
  // SYMPTOM ITEM
  // =====================================================

  Widget _buildSymptomItem(BuildContext context, SymptomLog symptom) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final severityColor = SymptomAppearance.color(symptom.severity);

    final date = DateFormat('dd/MM/yyyy').format(symptom.recordedAt.toLocal());

    final time = DateFormat('HH:mm').format(symptom.recordedAt.toLocal());

    final notes = symptom.notes?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Row(
          children: [
            Container(
              width: 50,
              height: 50,

              decoration: BoxDecoration(
                color: severityColor.withValues(alpha: 0.15),

                borderRadius: BorderRadius.circular(15),
              ),

              child: Icon(
                Icons.healing_outlined,
                color: severityColor,
                size: 26,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    symptom.symptom,

                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 5),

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
              enabled: !isBusy && symptom.id != null,

              tooltip: 'Kelola catatan',

              icon: const Icon(Icons.more_vert_rounded),

              onSelected: (value) {
                if (value == 'edit') {
                  onEdit(symptom);
                }

                if (value == 'delete') {
                  onDelete(symptom);
                }
              },

              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',

                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),

                      SizedBox(width: 12),

                      Text('Edit catatan'),
                    ],
                  ),
                ),

                PopupMenuItem(
                  value: 'delete',

                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded, color: colors.error),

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

        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),

          decoration: BoxDecoration(
            color: severityColor.withValues(alpha: 0.15),

            borderRadius: BorderRadius.circular(10),
          ),

          child: Row(
            mainAxisSize: MainAxisSize.min,

            children: [
              Container(
                width: 8,
                height: 8,

                decoration: BoxDecoration(
                  color: severityColor,
                  shape: BoxShape.circle,
                ),
              ),

              const SizedBox(width: 8),

              Flexible(
                child: Text(
                  '${symptomSeverityLabel(symptom.severity)} '
                  '(${symptom.severity}/5)',

                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        if (notes.isNotEmpty) ...[
          const SizedBox(height: 12),

          Container(
            width: double.infinity,

            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,

              borderRadius: BorderRadius.circular(12),
            ),

            child: Text(notes, style: theme.textTheme.bodyMedium),
          ),
        ],
      ],
    );
  }

  // =====================================================
  // EMPTY STATE
  // =====================================================

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),

        child: Column(
          children: [
            const Icon(Icons.assignment_outlined, color: _sage, size: 46),

            const SizedBox(height: 16),

            Text(
              'Belum ada catatan gejala',

              textAlign: TextAlign.center,

              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Catat gejala ketika kamu membutuhkannya '
              'untuk menyimpan riwayat kesehatan pribadi.',

              textAlign: TextAlign.center,

              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
