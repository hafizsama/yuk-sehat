import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../providers/activity_provider.dart';

class ActivityGoalDialog extends ConsumerStatefulWidget {
  const ActivityGoalDialog({super.key});

  static Future<void> show(BuildContext context) async {
    await showDialog<void>(
      context: context,

      barrierDismissible: false,

      builder: (_) => const ActivityGoalDialog(),
    );
  }

  @override
  ConsumerState<ActivityGoalDialog> createState() => _ActivityGoalDialogState();
}

class _ActivityGoalDialogState extends ConsumerState<ActivityGoalDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _stepsController;

  late final TextEditingController _minutesController;

  bool _isSaving = false;

  String? _errorMessage;

  static const Color _sage = Color(0xFF789487);

  // =====================================================
  // INITIAL STATE
  // =====================================================

  @override
  void initState() {
    super.initState();

    final stepsGoal = ref.read(activityStepGoalProvider);

    final minutesGoal = ref.read(activityMinutesGoalProvider);

    _stepsController = TextEditingController(text: stepsGoal.toString());

    _minutesController = TextEditingController(text: minutesGoal.toString());
  }

  @override
  void dispose() {
    _stepsController.dispose();
    _minutesController.dispose();

    super.dispose();
  }

  // =====================================================
  // VALIDATE STEP GOAL
  // =====================================================

  String? _validateSteps(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Masukkan target langkah.';
    }

    final steps = int.tryParse(text);

    if (steps == null || steps <= 0) {
      return 'Masukkan jumlah langkah yang valid.';
    }

    return null;
  }

  // =====================================================
  // VALIDATE MINUTES GOAL
  // =====================================================

  String? _validateMinutes(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Masukkan target durasi.';
    }

    final minutes = int.tryParse(text);

    if (minutes == null || minutes <= 0 || minutes > 1440) {
      return 'Masukkan durasi antara 1–1440 menit.';
    }

    return null;
  }

  // =====================================================
  // RESET GOALS
  // =====================================================

  void _resetGoals() {
    setState(() {
      _stepsController.text = AppConstants.defaultStepGoal.toString();

      _minutesController.text = AppConstants.defaultActivityGoal.toString();

      _errorMessage = null;
    });
  }

  // =====================================================
  // SAVE GOALS
  // =====================================================

  Future<void> _saveGoals() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final stepGoal = int.parse(_stepsController.text.trim());

    final minutesGoal = int.parse(_minutesController.text.trim());

    setState(() {
      _isSaving = true;

      _errorMessage = null;
    });

    try {
      await ref
          .read(activityGoalSettingsProvider.notifier)
          .setGoals(stepGoal: stepGoal, minutesGoal: minutesGoal);

      if (!mounted) return;

      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Target gagal disimpan. Silakan coba kembali.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // =====================================================
  // BUILD DIALOG
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),

      title: Row(
        children: [
          Container(
            width: 44,
            height: 44,

            decoration: BoxDecoration(
              color: _sage.withValues(alpha: 0.12),

              borderRadius: BorderRadius.circular(14),
            ),

            child: const Icon(Icons.flag_outlined, color: _sage, size: 24),
          ),

          const SizedBox(width: 12),

          const Expanded(child: Text('Target aktivitas')),
        ],
      ),

      content: SizedBox(
        width: 420,

        child: SingleChildScrollView(
          child: Form(
            key: _formKey,

            child: Column(
              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'Sesuaikan target aktivitas harianmu.',

                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 24),

                TextFormField(
                  controller: _stepsController,

                  enabled: !_isSaving,

                  keyboardType: TextInputType.number,

                  validator: _validateSteps,

                  decoration: const InputDecoration(
                    labelText: 'Target langkah',

                    suffixText: 'langkah',

                    prefixIcon: Icon(Icons.directions_walk_rounded),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _minutesController,

                  enabled: !_isSaving,

                  keyboardType: TextInputType.number,

                  validator: _validateMinutes,

                  decoration: const InputDecoration(
                    labelText: 'Target durasi aktivitas',

                    suffixText: 'menit',

                    prefixIcon: Icon(Icons.timer_outlined),
                  ),
                ),

                const SizedBox(height: 16),

                TextButton.icon(
                  onPressed: _isSaving ? null : _resetGoals,

                  icon: const Icon(Icons.restart_alt_rounded),

                  label: const Text('Kembalikan ke pengaturan awal'),
                ),

                const SizedBox(height: 12),

                Text(
                  'Target digunakan untuk pencatatan pribadi '
                  'dan bukan rekomendasi medis.',

                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 16),

                  Text(
                    _errorMessage!,

                    style: TextStyle(color: colors.error, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: _isSaving
              ? null
              : () {
                  Navigator.of(context).pop();
                },

          child: const Text('Batal'),
        ),

        FilledButton(
          onPressed: _isSaving ? null : _saveGoals,

          child: _isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,

                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Simpan target'),
        ),
      ],
    );
  }
}
