import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';

import '../../models/symptom_log.dart';
import '../../providers/symptom_provider.dart';

import 'symptom_form_screen.dart';

import 'widgets/symptom_summary_card.dart';
import 'widgets/symptom_history_card.dart';
import 'widgets/symptom_weekly_chart.dart';

class SymptomScreen extends ConsumerStatefulWidget {
  const SymptomScreen({super.key});

  @override
  ConsumerState<SymptomScreen> createState() => _SymptomScreenState();
}

class _SymptomScreenState extends ConsumerState<SymptomScreen> {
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
      await ref.read(symptomLogsProvider.notifier).refreshSymptoms();
    } catch (_) {
      if (!mounted) return;

      _showMessage('Data gejala gagal dimuat.');
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  // =====================================================
  // OPEN SYMPTOM FORM
  // =====================================================

  Future<void> _openForm({SymptomLog? symptom}) async {
    if (_isBusy) return;

    setState(() {
      _isBusy = true;
    });

    try {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => SymptomFormScreen(symptom: symptom)),
      );

      if (!mounted) return;

      if (result == true) {
        _showMessage(
          symptom == null
              ? 'Catatan gejala berhasil disimpan.'
              : 'Catatan gejala berhasil diperbarui.',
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
  // DELETE SYMPTOM
  // =====================================================

  Future<void> _deleteSymptom(SymptomLog symptom) async {
    final id = symptom.id;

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

            title: const Text('Hapus catatan gejala?'),

            content: Text(
              'Catatan ${symptom.symptom} akan '
              'dihapus secara permanen dari aplikasi.',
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

      await ref.read(symptomLogsProvider.notifier).deleteSymptom(id);

      if (!mounted) return;

      _showMessage('Catatan gejala berhasil dihapus.');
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

    final symptomsAsync = ref.watch(symptomLogsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan gejala'),

        centerTitle: false,

        actions: [
          IconButton(
            onPressed: _isBusy || symptomsAsync.isLoading ? null : _refresh,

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
                          'Pantau gejala kesehatanmu',

                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Simpan catatan gejala dan '
                          'perubahan yang kamu rasakan.',

                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(height: 24),

                        symptomsAsync.when(
                          loading: () => const Padding(
                            padding: EdgeInsets.all(40),

                            child: Center(child: CircularProgressIndicator()),
                          ),

                          error: (error, stackTrace) =>
                              _buildErrorState(context),

                          data: (symptoms) => _buildContent(
                            context,

                            symptoms: symptoms,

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
    required List<SymptomLog> symptoms,
    required bool isWide,
  }) {
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        const SymptomSummaryCard(),

        const SizedBox(height: 16),

        AppButton(
          label: 'Catat gejala',

          icon: Icons.add_rounded,

          onPressed: _isBusy
              ? null
              : () {
                  _openForm();
                },
        ),

        const SizedBox(height: 20),

        const SymptomWeeklyChart(),
      ],
    );

    final history = SymptomHistoryCard(
      logs: symptoms,

      isBusy: _isBusy,

      onEdit: (symptom) {
        _openForm(symptom: symptom);
      },

      onDelete: (symptom) {
        _deleteSymptom(symptom);
      },
    );

    // Tablet layout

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
            'Data gejala belum dapat dimuat',

            textAlign: TextAlign.center,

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
              'Catatan gejala hanya digunakan untuk '
              'pencatatan pribadi dan tidak menggantikan '
              'pemeriksaan atau diagnosis tenaga kesehatan. '
              'Jika membutuhkan pertolongan medis segera, '
              'hubungi layanan darurat.',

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
