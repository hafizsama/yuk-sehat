import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/water_provider.dart';

import 'widgets/custom_water_dialog.dart';
import 'widgets/hydration_progress_card.dart';
import 'widgets/water_goal_dialog.dart';
import 'widgets/water_history_card.dart';
import 'widgets/water_quick_add_card.dart';
import 'widgets/water_weekly_chart.dart';

class HydrationScreen extends ConsumerStatefulWidget {
  const HydrationScreen({super.key});

  @override
  ConsumerState<HydrationScreen> createState() => _HydrationScreenState();
}

class _HydrationScreenState extends ConsumerState<HydrationScreen> {
  static const Color _forest = Color(0xFF24473E);
  static const Color _sage = Color(0xFF789487);

  bool _isProcessing = false;

  // =====================================================
  // SNACKBAR
  // =====================================================

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    final colors = Theme.of(context).colorScheme;

    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? colors.error : _forest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // =====================================================
  // ADD WATER
  // =====================================================

  Future<void> _addWater(int amount) async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      await ref.read(waterLogsProvider.notifier).addWater(amount);

      if (!mounted) return;

      _showMessage('$amount ml air berhasil dicatat.');
    } catch (_) {
      if (!mounted) return;

      _showMessage(
        'Gagal mencatat konsumsi air. Silakan coba lagi.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // =====================================================
  // DELETE WATER
  // =====================================================

  Future<void> _deleteWater(int id) async {
    if (_isProcessing) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: Icon(
            Icons.delete_outline_rounded,
            color: colors.error,
            size: 32,
          ),
          title: const Text('Hapus catatan?'),
          content: const Text(
            'Catatan konsumsi air ini akan dihapus '
            'dan total konsumsi harian akan diperbarui.',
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

    if (!mounted || confirmed != true || _isProcessing) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      await ref.read(waterLogsProvider.notifier).deleteWater(id);

      if (!mounted) return;

      _showMessage('Catatan konsumsi air berhasil dihapus.');
    } catch (_) {
      if (!mounted) return;

      _showMessage('Gagal menghapus catatan konsumsi air.', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // =====================================================
  // CUSTOM WATER DIALOG
  // =====================================================

  Future<void> _openCustomWaterDialog() async {
    if (_isProcessing) return;

    await CustomWaterDialog.show(context);
  }

  // =====================================================
  // WATER GOAL DIALOG
  // =====================================================

  Future<void> _openWaterGoalDialog() async {
    if (_isProcessing) return;

    await WaterGoalDialog.show(context);
  }

  // =====================================================
  // REFRESH
  // =====================================================

  Future<void> _refresh() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      await ref.read(waterLogsProvider.notifier).refreshWater();

      if (!mounted) return;

      ref.invalidate(waterGoalSettingsProvider);

      await ref.read(waterGoalSettingsProvider.future);

      if (!mounted) return;

      ref.invalidate(weeklyWaterProvider);

      await ref.read(weeklyWaterProvider.future);
    } catch (_) {
      if (!mounted) return;

      _showMessage('Gagal memperbarui data hidrasi.', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // =====================================================
  // MAIN BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final logsAsync = ref.watch(waterLogsProvider);

    final isBusy = _isProcessing || logsAsync.isLoading;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Hidrasi'),
        centerTitle: false,
        elevation: 0,
        backgroundColor: theme.scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Atur target harian',
            onPressed: isBusy ? null : _openWaterGoalDialog,
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth >= 600;

            final horizontalPadding = isTablet ? 32.0 : 20.0;

            return RefreshIndicator(
              onRefresh: _refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  12,
                  horizontalPadding,
                  32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(context),

                        const SizedBox(height: 24),

                        if (isTablet)
                          _buildTabletLayout(isBusy: isBusy)
                        else
                          _buildMobileLayout(isBusy: isBusy),

                        const SizedBox(height: 24),

                        _buildHydrationInfo(context),

                        const SizedBox(height: 16),

                        Text(
                          'Target konsumsi air dapat '
                          'disesuaikan dengan kebutuhan '
                          'dan kondisi kesehatan Anda.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // =====================================================
  // HEADER
  // =====================================================

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KEBIASAAN SEHAT',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Konsumsi air',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Pantau konsumsi air dan bangun '
                'kebiasaan hidrasi yang lebih baik.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 16),

        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: _sage.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.water_drop_outlined, color: _sage, size: 30),
        ),
      ],
    );
  }

  // =====================================================
  // MOBILE LAYOUT
  // =====================================================

  Widget _buildMobileLayout({required bool isBusy}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HydrationProgressCard(onEditGoal: isBusy ? null : _openWaterGoalDialog),

        const SizedBox(height: 20),

        WaterQuickAddCard(
          onAddWater: _addWater,
          onCustomAmount: _openCustomWaterDialog,
          isLoading: isBusy,
        ),

        const SizedBox(height: 20),

        const WaterWeeklyChart(),

        const SizedBox(height: 20),

        _buildHistorySection(isBusy: isBusy),
      ],
    );
  }

  // =====================================================
  // TABLET LAYOUT
  // =====================================================

  Widget _buildTabletLayout({required bool isBusy}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HydrationProgressCard(
                onEditGoal: isBusy ? null : _openWaterGoalDialog,
              ),

              const SizedBox(height: 20),

              WaterQuickAddCard(
                onAddWater: _addWater,
                onCustomAmount: _openCustomWaterDialog,
                isLoading: isBusy,
              ),
            ],
          ),
        ),

        const SizedBox(width: 20),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const WaterWeeklyChart(),

              const SizedBox(height: 20),

              _buildHistorySection(isBusy: isBusy),
            ],
          ),
        ),
      ],
    );
  }

  // =====================================================
  // HISTORY SECTION
  // =====================================================

  Widget _buildHistorySection({required bool isBusy}) {
    final logsAsync = ref.watch(waterLogsProvider);

    return logsAsync.when(
      data: (logs) {
        return WaterHistoryCard(
          logs: logs,
          onDelete: _deleteWater,
          isLoading: isBusy,
        );
      },
      loading: () {
        return WaterHistoryCard(
          logs: const [],
          onDelete: _deleteWater,
          isLoading: true,
        );
      },
      error: (error, stackTrace) {
        return _buildHistoryError(context);
      },
    );
  }

  // =====================================================
  // HISTORY ERROR
  // =====================================================

  Widget _buildHistoryError(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline_rounded, color: colors.error, size: 36),

          const SizedBox(height: 12),

          Text(
            'Riwayat tidak dapat dimuat',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Terjadi kesalahan saat mengambil '
            'data konsumsi air.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 12),

          TextButton(
            onPressed: _isProcessing ? null : _refresh,
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // HYDRATION INFORMATION
  // =====================================================

  Widget _buildHydrationInfo(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _sage.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _sage.withValues(alpha: 0.20)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _sage.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.lightbulb_outline_rounded,
              color: colors.primary,
              size: 24,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kebiasaan kecil, manfaat besar',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Biasakan minum air secara teratur '
                  'sepanjang hari. Kebutuhan cairan '
                  'setiap orang dapat berbeda, '
                  'tergantung aktivitas, lingkungan, '
                  'dan kondisi kesehatan.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
