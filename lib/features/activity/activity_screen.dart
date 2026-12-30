import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';

import '../../models/activity_log.dart';
import '../../providers/activity_provider.dart';

import 'activity_form_screen.dart';

import 'widgets/activity_progress_card.dart';
import 'widgets/activity_summary_card.dart';
import 'widgets/activity_history_card.dart';
import 'widgets/activity_weekly_chart.dart';
import 'widgets/activity_goal_dialog.dart';

class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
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

    setState(() {
      _isBusy = true;
    });

    try {
      await ref.read(activityLogsProvider.notifier).refreshActivity();

      if (!mounted) return;

      ref.invalidate(activityGoalSettingsProvider);

      await ref.read(activityGoalSettingsProvider.future);
    } catch (error) {
      if (!mounted) return;

      _showMessage('Data gagal diperbarui. Silakan coba kembali.');
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  // =====================================================
  // OPEN ACTIVITY FORM
  // =====================================================

  Future<void> _openActivityForm({ActivityLog? record}) async {
    if (_isBusy) return;

    setState(() {
      _isBusy = true;
    });

    try {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => ActivityFormScreen(record: record)),
      );

      if (!mounted) return;

      if (result == true) {
        _showMessage(
          record == null
              ? 'Aktivitas berhasil disimpan.'
              : 'Aktivitas berhasil diperbarui.',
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
  // OPEN GOAL DIALOG
  // =====================================================

  Future<void> _openGoalDialog() async {
    if (_isBusy) return;

    setState(() {
      _isBusy = true;
    });

    try {
      await ActivityGoalDialog.show(context);
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  // =====================================================
  // DELETE ACTIVITY
  // =====================================================

  Future<void> _deleteActivity(ActivityLog activity) async {
    final id = activity.id;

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

            title: const Text('Hapus aktivitas?'),

            content: Text(
              'Catatan ${activity.activityType} '
              'akan dihapus secara permanen.',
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

      await ref.read(activityLogsProvider.notifier).deleteActivity(id);

      if (!mounted) return;

      _showMessage('Aktivitas berhasil dihapus.');
    } catch (error) {
      if (!mounted) return;

      _showMessage('Aktivitas gagal dihapus. Silakan coba kembali.');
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

    final logsAsync = ref.watch(activityLogsProvider);

    final isLoading = logsAsync.isLoading;

    final logs = logsAsync.asData?.value ?? <ActivityLog>[];

    final hasError = logsAsync.hasError;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aktivitas fisik'),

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
                          'Pantau aktivitasmu',

                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'Catat aktivitas dan langkah harian '
                          'untuk memantau kebiasaan bergerakmu.',

                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(height: 24),

                        if (isWide)
                          _buildTabletLayout(logs, isLoading, hasError)
                        else
                          _buildPhoneLayout(logs, isLoading, hasError),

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

  Widget _buildPhoneLayout(
    List<ActivityLog> logs,
    bool isLoading,
    bool hasError,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        ActivityProgressCard(
          onEditGoal: _isBusy || isLoading ? null : _openGoalDialog,
        ),

        const SizedBox(height: 16),

        _buildAddButton(isLoading || hasError),

        const SizedBox(height: 20),

        const ActivitySummaryCard(),

        const SizedBox(height: 20),

        const ActivityWeeklyChart(),

        const SizedBox(height: 20),

        _buildHistorySection(logs, isLoading, hasError),
      ],
    );
  }

  // =====================================================
  // TABLET LAYOUT
  // =====================================================

  Widget _buildTabletLayout(
    List<ActivityLog> logs,
    bool isLoading,
    bool hasError,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              ActivityProgressCard(
                onEditGoal: _isBusy || isLoading ? null : _openGoalDialog,
              ),

              const SizedBox(height: 16),

              _buildAddButton(isLoading || hasError),

              const SizedBox(height: 20),

              const ActivitySummaryCard(),
            ],
          ),
        ),

        const SizedBox(width: 24),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              const ActivityWeeklyChart(),

              const SizedBox(height: 20),

              _buildHistorySection(logs, isLoading, hasError),
            ],
          ),
        ),
      ],
    );
  }

  // =====================================================
  // ADD ACTIVITY BUTTON
  // =====================================================

  Widget _buildAddButton(bool disabled) {
    return AppButton(
      label: 'Catat aktivitas',

      icon: Icons.add_rounded,

      onPressed: _isBusy || disabled
          ? null
          : () {
              _openActivityForm();
            },
    );
  }

  // =====================================================
  // HISTORY SECTION
  // =====================================================

  Widget _buildHistorySection(
    List<ActivityLog> logs,
    bool isLoading,
    bool hasError,
  ) {
    if (hasError && !isLoading) {
      return AppCard(
        child: Column(
          children: [
            const Icon(Icons.error_outline_rounded, size: 36),

            const SizedBox(height: 12),

            const Text(
              'Riwayat aktivitas belum dapat dimuat.',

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

    return ActivityHistoryCard(
      logs: logs,

      isLoading: isLoading,

      onEdit: (record) {
        if (!_isBusy) {
          _openActivityForm(record: record);
        }
      },

      onDelete: (record) {
        if (!_isBusy) {
          _deleteActivity(record);
        }
      },
    );
  }
}
