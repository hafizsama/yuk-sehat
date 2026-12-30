import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../models/water_log.dart';

class WaterHistoryCard extends StatelessWidget {
  final List<WaterLog> logs;
  final ValueChanged<int> onDelete;
  final bool isLoading;

  const WaterHistoryCard({
    super.key,
    required this.logs,
    required this.onDelete,
    this.isLoading = false,
  });

  static const Color _forest = Color(0xFF24473E);
  static const Color _sage = Color(0xFF789487);
  static const Color _red = Color(0xFFB76E79);

  String _formatNumber(int value) {
    return NumberFormat.decimalPattern('id_ID').format(value);
  }

  int get _totalWater {
    return logs.fold<int>(0, (total, log) => total + log.amount);
  }

  @override
  Widget build(BuildContext context) {
    final sortedLogs = [...logs]
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),

          const SizedBox(height: 20),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (sortedLogs.isEmpty)
            _buildEmptyState(context)
          else ...[
            ...sortedLogs.map(
              (log) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildHistoryItem(context, log),
              ),
            ),

            const SizedBox(height: 6),

            _buildFooter(context),
          ],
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
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _sage.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(Icons.history_rounded, color: foreground, size: 24),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Riwayat hari ini',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                '${logs.length} catatan konsumsi air',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),

        if (!isLoading)
          Container(
            constraints: const BoxConstraints(maxWidth: 110),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _sage.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${_formatNumber(_totalWater)} ml',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ===================================================
  // HISTORY ITEM
  // ===================================================

  Widget _buildHistoryItem(BuildContext context, WaterLog log) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final foreground = theme.brightness == Brightness.dark
        ? const Color(0xFFA9C9B7)
        : _forest;

    final time = DateFormat('HH:mm').format(log.recordedAt.toLocal());

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _sage.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.water_drop_outlined, color: foreground, size: 24),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '+${_formatNumber(log.amount)} ml',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: foreground,
                  ),
                ),

                const SizedBox(height: 5),

                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: colors.onSurfaceVariant,
                    ),

                    const SizedBox(width: 5),

                    Text(
                      time,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          IconButton(
            tooltip: 'Hapus catatan',
            onPressed: log.id == null || isLoading
                ? null
                : () => _confirmDelete(context, log),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: _red,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  // ===================================================
  // DELETE CONFIRMATION
  // ===================================================

  Future<void> _confirmDelete(BuildContext context, WaterLog log) async {
    final id = log.id;

    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: const Icon(Icons.delete_outline_rounded, color: _red, size: 36),
          title: const Text('Hapus catatan?', textAlign: TextAlign.center),
          content: Text(
            'Catatan konsumsi air sebanyak '
            '${_formatNumber(log.amount)} ml '
            'akan dihapus dari riwayatmu.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Batal'),
            ),

            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!context.mounted) return;

    if (confirmed == true) {
      onDelete(id);
    }
  }

  // ===================================================
  // EMPTY STATE
  // ===================================================

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: _sage.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.water_drop_outlined,
              color: _sage,
              size: 36,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            'Belum ada catatan',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Mulai catat konsumsi air hari ini '
            'menggunakan pilihan jumlah air di atas.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // ===================================================
  // FOOTER
  // ===================================================

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 16,
          color: colors.onSurfaceVariant,
        ),

        const SizedBox(width: 8),

        Flexible(
          child: Text(
            'Catatan terbaru ditampilkan paling atas.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
