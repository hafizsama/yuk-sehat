import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../models/activity_log.dart';

enum _ActivityAction { edit, delete }

class ActivityHistoryCard extends StatelessWidget {
  final List<ActivityLog> logs;

  final ValueChanged<ActivityLog> onEdit;

  final ValueChanged<ActivityLog> onDelete;

  final bool isLoading;

  const ActivityHistoryCard({
    super.key,
    required this.logs,
    required this.onEdit,
    required this.onDelete,
    this.isLoading = false,
  });

  static const Color _sage = Color(0xFF789487);

  // =====================================================
  // ACTIVITY ICON
  // =====================================================

  IconData _activityIcon(String type) {
    switch (type.toLowerCase().trim()) {
      case 'berjalan kaki':
        return Icons.directions_walk_rounded;

      case 'berlari':
        return Icons.directions_run_rounded;

      case 'bersepeda':
        return Icons.directions_bike_rounded;

      case 'fitness':
        return Icons.fitness_center_rounded;

      case 'yoga':
        return Icons.self_improvement_rounded;

      case 'berenang':
        return Icons.pool_rounded;

      case 'sepak bola':
        return Icons.sports_soccer_rounded;

      case 'badminton':
        return Icons.sports_tennis_rounded;

      default:
        return Icons.sports_rounded;
    }
  }

  String _formatNumber(num value) {
    return NumberFormat.decimalPattern('id_ID').format(value);
  }

  // =====================================================
  // BUILD HISTORY CARD
  // =====================================================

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
                  'Riwayat aktivitas',

                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),

                decoration: BoxDecoration(
                  color: _sage.withValues(alpha: 0.12),

                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  '${logs.length} catatan',

                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            'Catatan aktivitas yang telah disimpan.',

            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 20),

          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),

                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (sortedLogs.isEmpty)
            _buildEmptyState(context)
          else
            ...List.generate(sortedLogs.length, (index) {
              final activity = sortedLogs[index];

              return Column(
                children: [
                  _buildHistoryItem(context, activity),

                  if (index < sortedLogs.length - 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),

                      child: Divider(),
                    ),
                ],
              );
            }),
        ],
      ),
    );
  }

  // =====================================================
  // HISTORY ITEM
  // =====================================================

  Widget _buildHistoryItem(BuildContext context, ActivityLog activity) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    final date = DateFormat('dd/MM/yyyy, HH:mm')
        .format(activity.recordedAt.toLocal());

    final notes = activity.notes?.trim() ?? '';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Container(
          width: 46,
          height: 46,

          decoration: BoxDecoration(
            color: _sage.withValues(alpha: 0.12),

            borderRadius: BorderRadius.circular(14),
          ),

          child: Icon(
            _activityIcon(activity.activityType),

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
                activity.activityType,

                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                date,

                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 10),

              Wrap(
                spacing: 6,
                runSpacing: 6,

                children: [
                  _buildDetailTag(
                    context,

                    icon: Icons.timer_outlined,

                    label: '${activity.durationMinutes} menit',
                  ),

                  if (activity.steps != null)
                    _buildDetailTag(
                      context,

                      icon: Icons.directions_walk_rounded,

                      label: '${_formatNumber(activity.steps!)} langkah',
                    ),

                  if (activity.calories != null)
                    _buildDetailTag(
                      context,

                      icon: Icons.local_fire_department_outlined,

                      label: '${_formatNumber(activity.calories!)} kcal',
                    ),
                ],
              ),

              if (notes.isNotEmpty) ...[
                const SizedBox(height: 10),

                Text(
                  notes,

                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),

        PopupMenuButton<_ActivityAction>(
          tooltip: 'Opsi aktivitas',

          enabled: !isLoading && activity.id != null,

          icon: const Icon(Icons.more_vert_rounded),

          onSelected: (action) {
            switch (action) {
              case _ActivityAction.edit:
                onEdit(activity);
                break;

              case _ActivityAction.delete:
                onDelete(activity);
                break;
            }
          },

          itemBuilder: (context) => [
            const PopupMenuItem<_ActivityAction>(
              value: _ActivityAction.edit,

              child: Row(
                children: [
                  Icon(Icons.edit_outlined),

                  SizedBox(width: 12),

                  Text('Edit'),
                ],
              ),
            ),

            PopupMenuItem<_ActivityAction>(
              value: _ActivityAction.delete,

              child: Row(
                children: [
                  Icon(Icons.delete_outline_rounded, color: colors.error),

                  const SizedBox(width: 12),

                  Text('Hapus', style: TextStyle(color: colors.error)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // =====================================================
  // DETAIL TAG
  // =====================================================

  Widget _buildDetailTag(
    BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),

      decoration: BoxDecoration(
        color: _sage.withValues(alpha: 0.10),

        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(icon, size: 14, color: _sage),

          const SizedBox(width: 5),

          Flexible(child: Text(label, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }

  // =====================================================
  // EMPTY STATE
  // =====================================================

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),

        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,

              decoration: BoxDecoration(
                color: _sage.withValues(alpha: 0.10),

                borderRadius: BorderRadius.circular(24),
              ),

              child: const Icon(
                Icons.directions_walk_rounded,

                color: _sage,

                size: 36,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              'Belum ada riwayat aktivitas',

              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),

              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(
              'Tambahkan aktivitas pertamamu '
              'untuk mulai memantau aktivitas harian.',

              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),

              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
