import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../models/sleep_log.dart';

enum _SleepAction { edit, delete }

class SleepHistoryCard extends StatelessWidget {
  final List<SleepLog> logs;

  final ValueChanged<SleepLog> onEdit;
  final ValueChanged<SleepLog> onDelete;

  final bool isLoading;

  const SleepHistoryCard({
    super.key,
    required this.logs,
    required this.onEdit,
    required this.onDelete,
    this.isLoading = false,
  });

  static const Color _sage = Color(0xFF789487);

  static const List<String> _qualityLabels = [
    'Sangat buruk',
    'Buruk',
    'Cukup',
    'Baik',
    'Sangat baik',
  ];

  String _formatDuration(int totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;

    if (hours == 0) {
      return '$minutes menit';
    }

    if (minutes == 0) {
      return '$hours jam';
    }

    return '$hours jam $minutes menit';
  }

  String _qualityLabel(int quality) {
    if (quality < 1 || quality > 5) {
      return 'Tidak tersedia';
    }

    return _qualityLabels[quality - 1];
  }

  Color _qualityColor(int quality) {
    if (quality <= 2) {
      return const Color(0xFFB76E79);
    }

    if (quality == 3) {
      return const Color(0xFFB58A42);
    }

    return const Color(0xFF527D65);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final sortedLogs = [...logs]
      ..sort((a, b) => b.wakeTime.compareTo(a.wakeTime));

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Text(
                  'Riwayat tidur',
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

          const SizedBox(height: 6),

          Text(
            'Catatan tidur yang telah disimpan.',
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
              final log = sortedLogs[index];

              return Column(
                children: [
                  _buildHistoryItem(context, log),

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

  Widget _buildHistoryItem(BuildContext context, SleepLog log) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    final sleepTime = log.sleepTime.toLocal();

    final wakeTime = log.wakeTime.toLocal();

    final sleepDate = DateFormat('dd/MM/yyyy, HH:mm').format(sleepTime);

    final wakeDate = DateFormat('dd/MM/yyyy, HH:mm').format(wakeTime);

    final notes = log.notes?.trim() ?? '';

    final qualityColor = _qualityColor(log.quality);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _sage.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.bedtime_outlined, color: _sage, size: 24),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatDuration(log.durationMinutes),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Tidur: $sleepDate',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                'Bangun: $wakeDate',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: qualityColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _qualityLabel(log.quality),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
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

        PopupMenuButton<_SleepAction>(
          tooltip: 'Opsi catatan',
          enabled: !isLoading && log.id != null,
          icon: const Icon(Icons.more_vert_rounded),

          onSelected: (action) {
            switch (action) {
              case _SleepAction.edit:
                onEdit(log);
                break;

              case _SleepAction.delete:
                onDelete(log);
                break;
            }
          },

          itemBuilder: (context) => [
            const PopupMenuItem<_SleepAction>(
              value: _SleepAction.edit,
              child: Row(
                children: [
                  Icon(Icons.edit_outlined),

                  SizedBox(width: 12),

                  Text('Edit'),
                ],
              ),
            ),

            PopupMenuItem<_SleepAction>(
              value: _SleepAction.delete,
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
              child: const Icon(Icons.bedtime_outlined, color: _sage, size: 36),
            ),

            const SizedBox(height: 16),

            Text(
              'Belum ada riwayat tidur',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(
              'Tambahkan catatan tidur pertamamu '
              'untuk mulai memantau kebiasaan tidur.',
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
