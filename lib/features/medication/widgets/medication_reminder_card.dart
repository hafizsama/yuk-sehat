import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_card.dart';
import '../../../providers/medication_provider.dart';

class MedicationReminderCard extends ConsumerWidget {
  final bool isBusy;

  const MedicationReminderCard({super.key, this.isBusy = false});

  static const Color _forest = Color(0xFF24473E);
  static const Color _sage = Color(0xFF789487);

  // =====================================================
  // CHANGE REMINDER SETTINGS
  // =====================================================

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    try {
      final result = await ref
          .read(medicationsProvider.notifier)
          .setRemindersEnabled(enabled);

      if (!context.mounted) return;

      final String message;

      if (enabled && !result) {
        message =
            'Izin notifikasi belum diberikan. '
            'Periksa pengaturan notifikasi perangkat.';
      } else if (enabled) {
        message = 'Pengingat jadwal berhasil diaktifkan.';
      } else {
        message = 'Pengingat jadwal dinonaktifkan.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengaturan pengingat gagal diperbarui.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // =====================================================
  // RETRY SYNCHRONIZATION
  // =====================================================

  Future<void> _retry(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(medicationsProvider.notifier).refreshMedications();
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sinkronisasi belum berhasil.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // =====================================================
  // BUILD CARD
  // =====================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final reminderStatus = ref.watch(medicationReminderStatusProvider);

    final medications = ref.watch(medicationsProvider);

    final busy = isBusy || medications.isLoading;

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,

                decoration: BoxDecoration(
                  color: _sage.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),

                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: _sage,
                  size: 25,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Text(
                  'Pengingat obat',

                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          reminderStatus.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(),
              ),
            ),

            error: (error, stackTrace) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'Sinkronisasi pengingat belum berhasil. '
                  'Jadwal notifikasi mungkin belum terbaru.',

                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.error,
                  ),
                ),

                const SizedBox(height: 8),

                Wrap(
                  spacing: 8,

                  children: [
                    TextButton(
                      onPressed: busy ? null : () => _retry(context, ref),

                      child: const Text('Coba lagi'),
                    ),

                    TextButton(
                      onPressed: busy
                          ? null
                          : () => _toggle(context, ref, false),

                      child: const Text('Nonaktifkan'),
                    ),
                  ],
                ),
              ],
            ),

            data: (status) {
              if (!status.supported) {
                return Text(
                  'Pengingat otomatis tersedia '
                  'pada perangkat Android.',

                  style: theme.textTheme.bodySmall,
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              status.enabled
                                  ? 'Pengingat aktif'
                                  : 'Pengingat nonaktif',

                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              status.enabled
                                  ? '${status.pendingCount} '
                                        'jadwal terdaftar'
                                  : 'Aktifkan notifikasi '
                                        'jadwal harian.',

                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Switch(
                        value: status.enabled,

                        onChanged:
                            busy ||
                                (!status.enabled && medications.asData == null)
                            ? null
                            : (value) {
                                _toggle(context, ref, value);
                              },
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Container(
                    width: double.infinity,

                    padding: const EdgeInsets.all(12),

                    decoration: BoxDecoration(
                      color: _sage.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),

                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: _forest,
                          size: 18,
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: Text(
                            'Pengingat tersedia untuk jadwal '
                            'aktif dengan frekuensi setiap hari. '
                            'Waktu notifikasi dapat tertunda '
                            'oleh sistem perangkat.',

                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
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
