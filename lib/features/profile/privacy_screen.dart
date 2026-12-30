import 'privacy_policy_screen.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_restart_scope.dart';

import '../../providers/water_provider.dart';
import '../../providers/sleep_provider.dart';
import '../../providers/activity_provider.dart';

import '../../services/data_management_service.dart';

import '../reports/health_report_screen.dart';

class PrivacyScreen extends ConsumerStatefulWidget {
  const PrivacyScreen({super.key});

  @override
  ConsumerState<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends ConsumerState<PrivacyScreen> {
  static const Color _forest = Color(0xFF24473E);

  static const Color _sage = Color(0xFF789487);

  bool _isDeleting = false;

  // ==========================================
  // CONFIRM DELETE
  // ==========================================

  Future<void> _confirmDelete() async {
    if (_isDeleting) {
      return;
    }

    bool isConfirmed = false;

    final confirmed = await showDialog<bool>(
      context: context,

      barrierDismissible: false,

      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final theme = Theme.of(context);

            return AlertDialog(
              icon: Icon(
                Icons.warning_amber_rounded,

                color: theme.colorScheme.error,

                size: 40,
              ),

              title: const Text('Hapus data kesehatan?'),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Tindakan ini akan menghapus '
                      'profil, seluruh catatan '
                      'kesehatan, dan jadwal obat.',
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Target harian akan dikembalikan '
                      'ke pengaturan awal dan '
                      'pengingat obat dinonaktifkan.',
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Data yang dihapus tidak dapat '
                      'dipulihkan melalui aplikasi.',

                      style: TextStyle(
                        color: theme.colorScheme.error,

                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text('Ketik HAPUS untuk melanjutkan.'),

                    const SizedBox(height: 10),

                    TextField(
                      textCapitalization: TextCapitalization.characters,

                      decoration: const InputDecoration(
                        labelText: 'Konfirmasi',

                        hintText: 'HAPUS',
                      ),

                      onChanged: (value) {
                        setDialogState(() {
                          isConfirmed = value.trim().toUpperCase() == 'HAPUS';
                        });
                      },
                    ),
                  ],
                ),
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
                    backgroundColor: theme.colorScheme.error,

                    foregroundColor: theme.colorScheme.onError,
                  ),

                  onPressed: isConfirmed
                      ? () {
                          Navigator.of(dialogContext).pop(true);
                        }
                      : null,

                  child: const Text('Hapus data'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    await _deleteHealthData();
  }

  // ==========================================
  // DELETE ALL HEALTH DATA
  // ==========================================

  Future<void> _deleteHealthData() async {
    if (_isDeleting) {
      return;
    }

    setState(() {
      _isDeleting = true;
    });

    // Ambil notifier sebelum operasi asynchronous.
    final waterNotifier = ref.read(waterGoalSettingsProvider.notifier);

    final sleepNotifier = ref.read(sleepGoalSettingsProvider.notifier);

    final activityNotifier = ref.read(activityGoalSettingsProvider.notifier);

    try {
      // Pastikan pengaturan target selesai dimuat.
      await ref.read(waterGoalSettingsProvider.future);

      await ref.read(sleepGoalSettingsProvider.future);

      await ref.read(activityGoalSettingsProvider.future);

      await DataManagementService.clearHealthData(
        resetTargets: () async {
          await waterNotifier.resetGoal();

          await sleepNotifier.resetGoal();

          await activityNotifier.resetGoals();
        },
      );

      if (!mounted) {
        return;
      }

      await showDialog<void>(
        context: context,

        barrierDismissible: false,

        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(
              Icons.check_circle_outline_rounded,

              color: _sage,

              size: 48,
            ),

            title: const Text('Data berhasil dihapus'),

            content: const Text(
              'Aplikasi akan dimuat ulang '
              'untuk memperbarui seluruh data.',
            ),

            actions: [
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },

                child: const Text('Lanjutkan'),
              ),
            ],
          );
        },
      );

      if (!mounted) {
        return;
      }

      AppRestartScope.restart(context);
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 6),

          content: Text(
            'Proses penghapusan belum selesai. '
            'Sebagian pengaturan mungkin sudah '
            'direset atau dinonaktifkan. '
            'Silakan coba kembali.',
          ),
        ),
      );

      setState(() {
        _isDeleting = false;
      });
    }
  }

  // ==========================================
  // OPEN PDF REPORT
  // ==========================================

  void _openReport() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const HealthReportScreen()));
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: !_isDeleting,

      child: Scaffold(
        appBar: AppBar(
          title: const Text('Privasi dan data'),

          centerTitle: false,
        ),

        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 600;

              return SingleChildScrollView(
                padding: EdgeInsets.all(isTablet ? 32 : 20),

                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        _buildHeader(),

                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _isDeleting
                                ? null
                                : () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const PrivacyPolicyScreen(),
                                      ),
                                    );
                                  },
                            icon: const Icon(Icons.description_outlined),
                            label: const Text('Baca kebijakan privasi'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),

                        _buildSectionTitle(
                          context,
                          'Penyimpanan dan penggunaan',
                        ),

                        const SizedBox(height: 14),

                        _buildInformationCard(
                          context: context,

                          icon: Icons.storage_rounded,

                          title: 'Penyimpanan lokal',

                          description:
                              'Profil dan catatan kesehatan '
                              'disimpan menggunakan '
                              'database SQLite pada '
                              'perangkat.',
                        ),

                        const SizedBox(height: 12),

                        _buildInformationCard(
                          context: context,

                          icon: Icons.lock_outline_rounded,

                          title: 'Pengaturan pribadi',

                          description:
                              'Pilihan tema dan target '
                              'harian disimpan menggunakan '
                              'penyimpanan pengaturan '
                              'lokal aplikasi.',
                        ),

                        const SizedBox(height: 12),

                        _buildInformationCard(
                          context: context,

                          icon: Icons.notifications_none_rounded,

                          title: 'Notifikasi pengingat',

                          description:
                              'Pengingat obat menggunakan '
                              'notifikasi lokal perangkat. '
                              'Isi notifikasi tidak '
                              'menampilkan nama atau '
                              'dosis obat.',
                        ),

                        const SizedBox(height: 28),

                        _buildSectionTitle(context, 'Kelola data'),

                        const SizedBox(height: 14),

                        _buildExportCard(context),

                        const SizedBox(height: 16),

                        _buildDeleteCard(context),

                        if (_isDeleting) ...[
                          const SizedBox(height: 20),

                          const LinearProgressIndicator(),

                          const SizedBox(height: 12),

                          const Center(child: Text('Menghapus data...')),
                        ],

                        const SizedBox(height: 24),

                        Text(
                          'Laporan PDF yang sebelumnya '
                          'diekspor atau dibagikan '
                          'serta salinan cadangan di luar '
                          'aplikasi tidak ikut terhapus.',

                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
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

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: _forest,

        borderRadius: BorderRadius.circular(24),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(
            Icons.verified_user_outlined,

            color: Colors.white,

            size: 40,
          ),

          const SizedBox(height: 18),

          const Text(
            'Data dalam kendalimu',

            style: TextStyle(
              color: Colors.white,

              fontWeight: FontWeight.w700,

              fontSize: 23,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Kelola informasi kesehatan pribadi '
            'dan tentukan bagaimana data '
            'digunakan atau dibagikan.',

            style: TextStyle(
              color: Color(0xFFDCE5DF),

              fontSize: 13,

              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SECTION TITLE
  // ==========================================

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,

      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w700),
    );
  }

  // ==========================================
  // INFORMATION CARD
  // ==========================================

  Widget _buildInformationCard({
    required BuildContext context,

    required IconData icon,

    required String title,

    required String description,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: theme.colorScheme.surface,

        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            width: 44,
            height: 44,

            decoration: BoxDecoration(
              color: _sage.withValues(alpha: 0.12),

              borderRadius: BorderRadius.circular(12),
            ),

            child: Icon(icon, color: _sage, size: 24),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  description,

                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,

                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // EXPORT CARD
  // ==========================================

  Widget _buildExportCard(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: theme.colorScheme.surface,

        borderRadius: BorderRadius.circular(20),

        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(
                Icons.picture_as_pdf_outlined,

                color: theme.colorScheme.primary,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  'Ekspor laporan kesehatan',

                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            'Lihat laporan kesehatan tujuh hari '
            'terakhir dalam format PDF sebelum '
            'membagikan atau mencetaknya.',

            style: theme.textTheme.bodySmall,
          ),

          const SizedBox(height: 16),

          FilledButton.icon(
            onPressed: _isDeleting ? null : _openReport,

            icon: const Icon(Icons.description_outlined),

            label: const Text('Lihat laporan PDF'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DELETE CARD
  // ==========================================

  Widget _buildDeleteCard(BuildContext context) {
    final theme = Theme.of(context);

    final errorColor = theme.colorScheme.error;

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: errorColor.withValues(alpha: 0.05),

        borderRadius: BorderRadius.circular(20),

        border: Border.all(color: errorColor.withValues(alpha: 0.35)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(Icons.delete_outline_rounded, color: errorColor),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  'Hapus data kesehatan',

                  style: theme.textTheme.titleMedium?.copyWith(
                    color: errorColor,

                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            'Hapus profil, riwayat kesehatan, '
            'jadwal obat, catatan mood dan gejala. '
            'Target dikembalikan ke pengaturan '
            'awal dan pengingat dinonaktifkan.',

            style: theme.textTheme.bodySmall,
          ),

          const SizedBox(height: 8),

          Text(
            'Pengaturan tema tetap dipertahankan.',

            style: theme.textTheme.bodySmall,
          ),

          const SizedBox(height: 18),

          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: errorColor,

              side: BorderSide(color: errorColor),
            ),

            onPressed: _isDeleting ? null : _confirmDelete,

            icon: const Icon(Icons.delete_outline_rounded),

            label: const Text('Hapus data kesehatan'),
          ),
        ],
      ),
    );
  }
}
