import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';

import '../../models/mood_log.dart';
import '../../providers/mood_provider.dart';

import 'mood_form_screen.dart';

import 'widgets/mood_summary_card.dart';
import 'widgets/mood_history_card.dart';
import 'widgets/mood_weekly_chart.dart';

class MoodScreen extends ConsumerStatefulWidget {
  const MoodScreen({super.key});

  @override
  ConsumerState<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends ConsumerState<MoodScreen> {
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
      await ref.read(moodLogsProvider.notifier).refreshMoods();
    } catch (_) {
      if (!mounted) return;

      _showMessage('Data suasana hati gagal dimuat.');
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  // =====================================================
  // OPEN MOOD FORM
  // =====================================================

  Future<void> _openForm({MoodLog? mood}) async {
    if (_isBusy) return;

    setState(() {
      _isBusy = true;
    });

    try {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => MoodFormScreen(mood: mood)),
      );

      if (!mounted) return;

      if (result == true) {
        _showMessage(
          mood == null
              ? 'Catatan suasana hati berhasil disimpan.'
              : 'Catatan suasana hati berhasil diperbarui.',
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
  // DELETE MOOD
  // =====================================================

  Future<void> _deleteMood(MoodLog mood) async {
    final id = mood.id;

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

            title: const Text('Hapus catatan?'),

            content: const Text(
              'Catatan suasana hati ini akan dihapus '
              'secara permanen dari aplikasi.',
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

      await ref.read(moodLogsProvider.notifier).deleteMood(id);

      if (!mounted) return;

      _showMessage('Catatan suasana hati berhasil dihapus.');
    } catch (_) {
      if (!mounted) return;

      _showMessage('Catatan gagal dihapus. Silakan coba kembali.');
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

    final moodsAsync = ref.watch(moodLogsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Suasana hati'),

        centerTitle: false,

        actions: [
          IconButton(
            onPressed: _isBusy || moodsAsync.isLoading ? null : _refresh,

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
                          'Kenali perasaanmu',

                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Catat suasana hati dan pahami '
                          'perubahan perasaanmu dari waktu '
                          'ke waktu.',

                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(height: 24),

                        moodsAsync.when(
                          loading: () => const Padding(
                            padding: EdgeInsets.all(40),

                            child: Center(child: CircularProgressIndicator()),
                          ),

                          error: (error, stackTrace) =>
                              _buildErrorState(context),

                          data: (moods) => _buildContent(
                            context,
                            moods: moods,
                            isWide: isWide,
                          ),
                        ),

                        const SizedBox(height: 24),

                        _buildInformationCard(context),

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
  // RESPONSIVE CONTENT
  // =====================================================

  Widget _buildContent(
    BuildContext context, {
    required List<MoodLog> moods,
    required bool isWide,
  }) {
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        const MoodSummaryCard(),

        const SizedBox(height: 16),

        AppButton(
          label: 'Catat suasana hati',

          icon: Icons.add_rounded,

          onPressed: _isBusy
              ? null
              : () {
                  _openForm();
                },
        ),

        const SizedBox(height: 20),

        const MoodWeeklyChart(),
      ],
    );

    final history = MoodHistoryCard(
      logs: moods,

      isBusy: _isBusy,

      onEdit: (mood) {
        _openForm(mood: mood);
      },

      onDelete: (mood) {
        _deleteMood(mood);
      },
    );

    // Tablet and large screen layout

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Expanded(flex: 5, child: summary),

          const SizedBox(width: 24),

          Expanded(flex: 6, child: history),
        ],
      );
    }

    // Mobile layout

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [summary, const SizedBox(height: 24), history],
    );
  }

  // =====================================================
  // ERROR STATE
  // =====================================================

  Widget _buildErrorState(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(28),

      child: Column(
        children: [
          Icon(
            Icons.error_outline_rounded,

            color: theme.colorScheme.error,

            size: 42,
          ),

          const SizedBox(height: 16),

          Text(
            'Data belum dapat dimuat',

            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Silakan coba memuat ulang catatan.',
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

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
              'Mood Tracker merupakan alat pencatatan '
              'suasana hati pribadi, bukan alat diagnosis '
              'kesehatan mental. Jika membutuhkan bantuan, '
              'konsultasikan dengan tenaga profesional.',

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
