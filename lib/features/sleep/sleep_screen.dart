import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';

import '../../models/sleep_log.dart';
import '../../providers/sleep_provider.dart';

import 'sleep_form_screen.dart';

import 'widgets/sleep_progress_card.dart';
import 'widgets/sleep_quality_card.dart';
import 'widgets/sleep_history_card.dart';
import 'widgets/sleep_weekly_chart.dart';
import 'widgets/sleep_goal_dialog.dart';

class SleepScreen extends ConsumerStatefulWidget {
  const SleepScreen({super.key});

  @override
  ConsumerState<SleepScreen> createState() => _SleepScreenState();
}

class _SleepScreenState extends ConsumerState<SleepScreen> {
  bool _isBusy = false;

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

    try {
      await ref.read(sleepLogsProvider.notifier).refreshSleep();

      if (!mounted) return;

      ref.invalidate(sleepGoalSettingsProvider);

      await ref.read(sleepGoalSettingsProvider.future);
    } catch (error) {
      if (!mounted) return;

      _showMessage('Data gagal diperbarui. Silakan coba kembali.');
    }
  }

  // =====================================================
  // OPEN SLEEP FORM
  // =====================================================

  Future<void> _openSleepForm({SleepLog? record}) async {
    if (_isBusy) return;

    setState(() {
      _isBusy = true;
    });

    try {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => SleepFormScreen(record: record)),
      );

      if (!mounted) return;

      if (result == true) {
        _showMessage(
          record == null
              ? 'Catatan tidur berhasil disimpan.'
              : 'Catatan tidur berhasil diperbarui.',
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
  // OPEN SLEEP GOAL
  // =====================================================

  Future<void> _openGoalDialog() async {
    if (_isBusy) return;

    setState(() {
      _isBusy = true;
    });

    try {
      await SleepGoalDialog.show(context);
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  // =====================================================
  // DELETE SLEEP RECORD
  // =====================================================

  Future<void> _deleteRecord(SleepLog record) async {
    if (_isBusy || record.id == null) {
      return;
    }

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

          title: const Text('Hapus catatan tidur?'),

          content: const Text(
            'Catatan tidur ini akan dihapus secara permanen.',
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

    if (!mounted || confirmed != true || _isBusy) {
      return;
    }

    setState(() {
      _isBusy = true;
    });

    try {
      await ref.read(sleepLogsProvider.notifier).deleteSleep(record.id!);

      if (!mounted) return;

      _showMessage('Catatan tidur berhasil dihapus.');
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        'Catatan belum berhasil diproses. '
        'Segarkan riwayat dan periksa kembali.',
      );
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

    final logsAsync = ref.watch(sleepLogsProvider);

    final isLoading = logsAsync.isLoading;

    final logs = logsAsync.asData?.value ?? <SleepLog>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pencatatan tidur'),

        centerTitle: false,

        actions: [
          IconButton(
            onPressed: _isBusy || isLoading ? null : _refresh,

            tooltip: 'Perbarui data',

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
                          'Pantau pola tidurmu',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Catat durasi dan kualitas tidur '
                          'untuk memahami kebiasaan istirahatmu.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(height: 24),

                        if (isWide)
                          _buildTabletLayout(
                            logs,
                            isLoading,
                            logsAsync.hasError,
                          )
                        else
                          _buildPhoneLayout(
                            logs,
                            isLoading,
                            logsAsync.hasError,
                          ),

                        const SizedBox(height: 20),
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
  // PHONE LAYOUT
  // =====================================================

  Widget _buildPhoneLayout(List<SleepLog> logs, bool isLoading, bool hasError) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SleepProgressCard(
          onEditGoal: _isBusy || isLoading ? null : _openGoalDialog,
        ),

        const SizedBox(height: 16),

        _buildAddButton(isLoading || hasError),

        const SizedBox(height: 20),

        const SleepQualityCard(),

        const SizedBox(height: 20),

        const SleepWeeklyChart(),

        const SizedBox(height: 20),

        _buildHistorySection(logs, isLoading, hasError),
      ],
    );
  }

  // =====================================================
  // TABLET LAYOUT
  // =====================================================

  Widget _buildTabletLayout(
    List<SleepLog> logs,
    bool isLoading,
    bool hasError,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Expanded(
          flex: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SleepProgressCard(
                onEditGoal: _isBusy || isLoading ? null : _openGoalDialog,
              ),

              const SizedBox(height: 16),

              _buildAddButton(isLoading || hasError),

              const SizedBox(height: 20),

              const SleepQualityCard(),
            ],
          ),
        ),

        const SizedBox(width: 24),

        Expanded(
          flex: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SleepWeeklyChart(),

              const SizedBox(height: 20),

              _buildHistorySection(logs, isLoading, hasError),
            ],
          ),
        ),
      ],
    );
  }

  // =====================================================
  // ADD BUTTON
  // =====================================================

  Widget _buildAddButton(bool disabled) {
    return AppButton(
      label: 'Catat waktu tidur',

      icon: Icons.add_rounded,

      onPressed: _isBusy || disabled
          ? null
          : () {
              _openSleepForm();
            },
    );
  }

  // =====================================================
  // HISTORY SECTION
  // =====================================================

  Widget _buildHistorySection(
    List<SleepLog> logs,
    bool isLoading,
    bool hasError,
  ) {
    if (hasError) {
      return AppCard(
        child: Column(
          children: [
            const Icon(Icons.error_outline_rounded, size: 36),

            const SizedBox(height: 12),

            const Text(
              'Riwayat tidur belum dapat dimuat.',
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

    return SleepHistoryCard(
      logs: logs,

      isLoading: isLoading,

      onEdit: (record) {
        if (!_isBusy) {
          _openSleepForm(record: record);
        }
      },

      onDelete: (record) {
        if (!_isBusy) {
          _deleteRecord(record);
        }
      },
    );
  }
}
