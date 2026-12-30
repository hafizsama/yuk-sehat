import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../models/health_record.dart';
import '../../providers/health_provider.dart';

import 'health_form_screen.dart';
import 'widgets/bmi_card.dart';
import 'widgets/health_record_card.dart';
import 'widgets/health_summary_card.dart';

class HealthScreen extends ConsumerStatefulWidget {
  const HealthScreen({super.key});

  @override
  ConsumerState<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends ConsumerState<HealthScreen> {
  bool _isDeleting = false;

  Future<void> _openHealthForm({HealthRecord? record}) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => HealthFormScreen(record: record)));

    if (!mounted) return;

    ref.invalidate(healthRecordsProvider);
  }

  Future<void> _refresh() async {
    ref.invalidate(healthRecordsProvider);
    await ref.read(healthRecordsProvider.future);
  }

  Future<void> _deleteRecord(HealthRecord record) async {
    final id = record.id;

    if (id == null || _isDeleting) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return AlertDialog(
          icon: Icon(
            Icons.delete_outline_rounded,
            color: colors.error,
            size: 32,
          ),
          title: const Text('Hapus catatan?'),
          content: const Text(
            'Catatan kesehatan ini akan dihapus secara '
            'permanen. Tindakan ini tidak dapat dibatalkan.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true || _isDeleting) {
      return;
    }

    setState(() => _isDeleting = true);

    try {
      await ref.read(healthRecordsProvider.notifier).deleteRecord(id);

      if (!mounted) return;

      final result = ref.read(healthRecordsProvider);

      if (result.hasError) {
        throw StateError('Gagal menghapus catatan.');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Catatan kesehatan berhasil dihapus.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menghapus catatan. Silakan coba lagi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(healthRecordsProvider);

    return recordsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _buildErrorState(context),
      data: (records) {
        final latestRecord = records.isNotEmpty ? records.first : null;

        return RefreshIndicator(
          onRefresh: _refresh,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 600;

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(isTablet ? 32 : 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(context, isTablet),

                        const SizedBox(height: 24),

                        _buildOverviewCard(context, records.length),

                        const SizedBox(height: 28),

                        _buildSectionTitle(
                          context,
                          'Ringkasan kesehatan',
                          'Hasil pengukuran kesehatan terakhirmu',
                        ),

                        const SizedBox(height: 16),

                        HealthSummaryCard(record: latestRecord),

                        const SizedBox(height: 24),

                        BmiCard(bmi: latestRecord?.bmi),

                        const SizedBox(height: 28),

                        _buildHistoryHeader(context, records.length),

                        const SizedBox(height: 16),

                        if (records.isEmpty)
                          _buildEmptyState(context)
                        else
                          _buildHistoryList(records, isTablet),

                        const SizedBox(height: 24),

                        _buildDisclaimer(context),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, bool isTablet) {
    final theme = Theme.of(context);

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kesehatan',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Kenali dan pantau kondisi tubuhmu.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );

    final button = AppButton(
      label: 'Tambah catatan',
      icon: Icons.add_rounded,
      fullWidth: !isTablet,
      onPressed: () => _openHealthForm(),
    );

    if (isTablet) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: heading),
          const SizedBox(width: 16),
          button,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [heading, const SizedBox(height: 20), button],
    );
  }

  Widget _buildOverviewCard(BuildContext context, int totalRecords) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.onPrimary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.monitor_heart_outlined,
              color: colors.onPrimary,
              size: 26,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            'Kesehatan dimulai dari kesadaran.',
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Catat kondisi tubuh secara rutin untuk '
            'memahami perkembangan kesehatanmu.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onPrimary.withValues(alpha: 0.85),
              height: 1.6,
            ),
          ),

          const SizedBox(height: 24),

          Divider(color: colors.onPrimary.withValues(alpha: 0.20)),

          const SizedBox(height: 12),

          Row(
            children: [
              Text(
                '$totalRecords',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Catatan kesehatan tersimpan',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    BuildContext context,
    String title,
    String subtitle,
  ) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryHeader(BuildContext context, int totalRecords) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildSectionTitle(
            context,
            'Riwayat kesehatan',
            'Pantau perkembangan dari waktu ke waktu',
          ),
        ),

        const SizedBox(width: 12),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$totalRecords catatan',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryList(List<HealthRecord> records, bool isTablet) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 16.0;

        final columns = isTablet && constraints.maxWidth >= 720 ? 2 : 1;

        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: records.map((record) {
            return SizedBox(
              width: itemWidth,
              child: HealthRecordCard(
                record: record,
                onEdit: _isDeleting
                    ? null
                    : () => _openHealthForm(record: record),
                onDelete: _isDeleting ? null : () => _deleteRecord(record),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(28),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                Icons.assignment_outlined,
                color: colors.primary,
                size: 36,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Belum ada catatan kesehatan',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Mulai mencatat kondisi tubuhmu untuk '
              'memantau perkembangan kesehatan.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 24),

            AppButton(
              label: 'Buat catatan pertama',
              icon: Icons.add_rounded,
              fullWidth: false,
              onPressed: () => _openHealthForm(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, color: colors.error, size: 48),

            const SizedBox(height: 16),

            Text(
              'Gagal memuat data kesehatan',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),

            const SizedBox(height: 8),

            Text(
              'Terjadi kesalahan saat memuat catatan. '
              'Silakan coba kembali.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),

            const SizedBox(height: 24),

            AppButton(
              label: 'Coba lagi',
              icon: Icons.refresh_rounded,
              fullWidth: false,
              onPressed: () {
                ref.invalidate(healthRecordsProvider);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDisclaimer(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: colors.onSurfaceVariant,
            size: 20,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              'Yuk Sehat merupakan aplikasi pencatatan '
              'kesehatan mandiri dan bukan alat diagnosis '
              'medis. Konsultasikan kondisi kesehatan '
              'dengan tenaga medis profesional.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
