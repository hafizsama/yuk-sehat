import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../models/mood_log.dart';
import '../../../providers/mood_provider.dart';

import 'mood_summary_card.dart';

class MoodHistoryCard extends StatelessWidget {
  final List<MoodLog> logs;
  final ValueChanged<MoodLog> onEdit;
  final ValueChanged<MoodLog> onDelete;
  final bool isBusy;

  const MoodHistoryCard({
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
                  'Riwayat suasana hati',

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
              _buildMoodItem(context, sortedLogs[i]),

              if (i < sortedLogs.length - 1) const Divider(height: 26),
            ],
        ],
      ),
    );
  }

  // =====================================================
  // MOOD HISTORY ITEM
  // =====================================================

  Widget _buildMoodItem(BuildContext context, MoodLog mood) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final color = MoodAppearance.color(mood.moodLevel);

    final date = DateFormat('dd/MM/yyyy').format(mood.recordedAt.toLocal());

    final time = DateFormat('HH:mm').format(mood.recordedAt.toLocal());

    final notes = mood.notes?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Row(
          children: [
            Container(
              width: 52,
              height: 52,

              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),

                borderRadius: BorderRadius.circular(16),
              ),

              child: Icon(
                MoodAppearance.icon(mood.moodLevel),
                color: color,
                size: 32,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    moodLabel(mood.moodLevel),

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
              enabled: !isBusy && mood.id != null,

              tooltip: 'Kelola catatan',

              icon: const Icon(Icons.more_vert_rounded),

              onSelected: (value) {
                if (value == 'edit') {
                  onEdit(mood);
                } else if (value == 'delete') {
                  onDelete(mood);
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
            const Icon(
              Icons.sentiment_satisfied_outlined,
              color: _sage,
              size: 48,
            ),

            const SizedBox(height: 16),

            Text(
              'Belum ada riwayat suasana hati',

              textAlign: TextAlign.center,

              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Tambahkan catatan pertamamu untuk '
              'mulai mengenali perubahan suasana hati.',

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
