import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';
import '../../../models/medication.dart';

enum _MedicationAction { edit, delete }

class MedicationCard extends StatelessWidget {
  final Medication medication;

  final VoidCallback? onEdit;

  final VoidCallback? onDelete;

  final ValueChanged<bool>? onActiveChanged;

  const MedicationCard({
    super.key,
    required this.medication,
    this.onEdit,
    this.onDelete,
    this.onActiveChanged,
  });

  static const Color _sage = Color(0xFF789487);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    final instructions = medication.instructions?.trim() ?? '';

    final statusColor = medication.isActive ? _sage : colors.onSurfaceVariant;

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          // HEADER

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Container(
                width: 48,
                height: 48,

                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),

                  borderRadius: BorderRadius.circular(14),
                ),

                child: Icon(
                  Icons.medication_outlined,

                  color: statusColor,

                  size: 27,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      medication.name,

                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      medication.dosage,

                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuButton<_MedicationAction>(
                tooltip: 'Opsi jadwal',

                enabled: onEdit != null || onDelete != null,

                icon: const Icon(Icons.more_vert_rounded),

                onSelected: (action) {
                  switch (action) {
                    case _MedicationAction.edit:
                      onEdit?.call();
                      break;

                    case _MedicationAction.delete:
                      onDelete?.call();
                      break;
                  }
                },

                itemBuilder: (context) => [
                  if (onEdit != null)
                    const PopupMenuItem<_MedicationAction>(
                      value: _MedicationAction.edit,

                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined),

                          SizedBox(width: 12),

                          Text('Edit'),
                        ],
                      ),
                    ),

                  if (onDelete != null)
                    PopupMenuItem<_MedicationAction>(
                      value: _MedicationAction.delete,

                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,

                            color: colors.error,
                          ),

                          const SizedBox(width: 12),

                          Text('Hapus', style: TextStyle(color: colors.error)),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // SCHEDULE DETAILS
          Wrap(
            spacing: 8,

            runSpacing: 8,

            children: [
              _buildTag(
                context,

                icon: Icons.access_time_rounded,

                label: medication.scheduleTime,
              ),

              _buildTag(
                context,

                icon: Icons.repeat_rounded,

                label: medication.frequency,
              ),
            ],
          ),

          if (instructions.isNotEmpty) ...[
            const SizedBox(height: 16),

            Text(
              'Petunjuk tambahan',

              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              instructions,

              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],

          const SizedBox(height: 12),

          const Divider(),

          // SCHEDULE STATUS
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      medication.isActive ? 'Jadwal aktif' : 'Jadwal nonaktif',

                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'Status pencatatan jadwal',

                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              Switch(value: medication.isActive, onChanged: onActiveChanged),
            ],
          ),
        ],
      ),
    );
  }

  // =====================================================
  // DETAIL TAG
  // =====================================================

  Widget _buildTag(
    BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),

      decoration: BoxDecoration(
        color: _sage.withValues(alpha: 0.12),

        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(icon, color: _sage, size: 18),

          const SizedBox(width: 8),

          Flexible(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
