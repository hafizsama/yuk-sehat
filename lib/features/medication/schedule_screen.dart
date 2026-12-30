import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';

import '../../models/medication.dart';
import '../../providers/medication_provider.dart';

import 'medication_form_screen.dart';

import 'widgets/medication_summary_card.dart';
import 'widgets/medication_card.dart';
import 'widgets/medication_reminder_card.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  bool _isBusy = false;

  static const Color _sage = Color(0xFF789487);

  // =====================================================
  // SHOW MESSAGE
  // =====================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  // =====================================================
  // REFRESH DATA
  // =====================================================

  Future<void> _refresh() async {
    if (_isBusy) return;

    setState(() {
      _isBusy = true;
    });

    try {
      await ref.read(medicationsProvider.notifier).refreshMedications();
    } catch (error) {
      if (!mounted) return;

      _showMessage('Jadwal gagal dimuat. Silakan coba kembali.');
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  // =====================================================
  // OPEN MEDICATION FORM
  // =====================================================

  Future<void> _openForm({Medication? medication}) async {
    if (_isBusy) return;

    setState(() {
      _isBusy = true;
    });

    try {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => MedicationFormScreen(medication: medication),
        ),
      );

      if (!mounted) return;

      if (result == true) {
        _showMessage(
          medication == null
              ? 'Jadwal obat berhasil ditambahkan.'
              : 'Jadwal obat berhasil diperbarui.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  // =====================================================
  // CHANGE SCHEDULE STATUS
  // =====================================================

  Future<void> _changeStatus(Medication medication, bool isActive) async {
    if (_isBusy) return;

    setState(() {
      _isBusy = true;
    });

    try {
      await ref
          .read(medicationsProvider.notifier)
          .setMedicationActive(medication, isActive);

      if (!mounted) return;

      _showMessage(isActive ? 'Jadwal diaktifkan.' : 'Jadwal dinonaktifkan.');
    } catch (error) {
      if (!mounted) return;

      _showMessage('Status jadwal gagal diperbarui.');
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  // =====================================================
  // DELETE MEDICATION
  // =====================================================

  Future<void> _deleteMedication(Medication medication) async {
    final id = medication.id;

    if (_isBusy || id == null) {
      return;
    }

    setState(() {
      _isBusy = true;
    });

    try {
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

            title: const Text('Hapus jadwal obat?'),

            content: Text(
              'Catatan jadwal ${medication.name} '
              'akan dihapus dari aplikasi.',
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
                  backgroundColor: colors.error,

                  foregroundColor: colors.onError,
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

      if (!mounted || confirmed != true) {
        return;
      }

      await ref.read(medicationsProvider.notifier).deleteMedication(id);

      if (!mounted) return;

      _showMessage('Jadwal obat berhasil dihapus.');
    } catch (error) {
      if (!mounted) return;

      _showMessage('Jadwal obat gagal dihapus.');
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  // =====================================================
  // BUILD SCREEN
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final medicationsAsync = ref.watch(medicationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal obat'),

        centerTitle: false,

        actions: [
          IconButton(
            onPressed: _isBusy || medicationsAsync.isLoading ? null : _refresh,

            tooltip: 'Perbarui jadwal',

            icon: const Icon(Icons.refresh_rounded),
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,

          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 760;

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),

                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 28 : 16,

                  vertical: 20,
                ),

                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,

                      children: [
                        Text(
                          'Kelola jadwal obatmu',

                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Catat jadwal sesuai petunjuk '
                          'penggunaan obat yang diterima.',

                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(height: 24),

                        MedicationReminderCard(isBusy: _isBusy),

                        const SizedBox(height: 20),

                        medicationsAsync.when(
                          loading: () => const Padding(
                            padding: EdgeInsets.all(40),

                            child: Center(child: CircularProgressIndicator()),
                          ),

                          error: (error, stackTrace) =>
                              _buildErrorState(context),

                          data: (medications) {
                            final active = medications
                                .where((item) => item.isActive)
                                .toList();

                            final inactive = medications
                                .where((item) => !item.isActive)
                                .toList();

                            return _buildContent(
                              context,

                              active: active,

                              inactive: inactive,

                              isWide: isWide,
                            );
                          },
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // =====================================================
  // RESPONSIVE CONTENT
  // =====================================================

  Widget _buildContent(
    BuildContext context, {
    required List<Medication> active,
    required List<Medication> inactive,
    required bool isWide,
  }) {
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        MedicationSummaryCard(
          activeCount: active.length,

          inactiveCount: inactive.length,
        ),

        const SizedBox(height: 16),

        AppButton(
          label: 'Tambah jadwal obat',

          icon: Icons.add_rounded,

          onPressed: _isBusy
              ? null
              : () {
                  _openForm();
                },
        ),

        const SizedBox(height: 20),

        _buildInformationCard(context),
      ],
    );

    final schedules = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        _buildSection(
          context,

          title: 'Jadwal aktif',

          medications: active,

          emptyMessage: 'Belum ada jadwal obat aktif.',
        ),

        const SizedBox(height: 24),

        _buildSection(
          context,

          title: 'Jadwal nonaktif',

          medications: inactive,

          emptyMessage: 'Tidak ada jadwal nonaktif.',
        ),
      ],
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Expanded(flex: 2, child: summary),

          const SizedBox(width: 24),

          Expanded(flex: 3, child: schedules),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [summary, const SizedBox(height: 24), schedules],
    );
  }

  // =====================================================
  // SCHEDULE SECTION
  // =====================================================

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Medication> medications,
    required String emptyMessage,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,

                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Text(
              '${medications.length} jadwal',

              style: theme.textTheme.bodySmall,
            ),
          ],
        ),

        const SizedBox(height: 14),

        if (medications.isEmpty)
          _buildEmptyState(context, emptyMessage)
        else
          ...medications.map((medication) {
            final disabled = _isBusy || medication.id == null;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),

              child: MedicationCard(
                medication: medication,

                onEdit: disabled
                    ? null
                    : () {
                        _openForm(medication: medication);
                      },

                onDelete: disabled
                    ? null
                    : () {
                        _deleteMedication(medication);
                      },

                onActiveChanged: disabled
                    ? null
                    : (value) {
                        _changeStatus(medication, value);
                      },
              ),
            );
          }),
      ],
    );
  }

  // =====================================================
  // EMPTY STATE
  // =====================================================

  Widget _buildEmptyState(BuildContext context, String message) {
    final theme = Theme.of(context);

    return AppCard(
      child: SizedBox(
        width: double.infinity,

        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),

          child: Column(
            children: [
              const Icon(
                Icons.medication_liquid_outlined,

                color: _sage,

                size: 38,
              ),

              const SizedBox(height: 12),

              Text(
                message,

                textAlign: TextAlign.center,

                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // ERROR STATE
  // =====================================================

  Widget _buildErrorState(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          const Icon(Icons.error_outline_rounded, size: 36),

          const SizedBox(height: 12),

          const Text(
            'Data jadwal belum dapat dimuat.',

            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 12),

          TextButton.icon(
            onPressed: _isBusy ? null : _refresh,

            icon: const Icon(Icons.refresh_rounded),

            label: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // INFORMATION CARD
  // =====================================================

  Widget _buildInformationCard(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: _sage.withValues(alpha: 0.10),

        borderRadius: BorderRadius.circular(14),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.info_outline_rounded, color: _sage, size: 22),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              'Jadwal ini merupakan catatan pribadi. '
              'Pengingat otomatis dapat diaktifkan '
              'untuk jadwal harian. '
              'Menonaktifkan jadwal tidak berarti '
              'menghentikan penggunaan obat.',

              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
