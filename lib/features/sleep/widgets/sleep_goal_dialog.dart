import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../providers/sleep_provider.dart';

class SleepGoalDialog extends ConsumerStatefulWidget {
  const SleepGoalDialog({super.key});

  static Future<void> show(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const SleepGoalDialog(),
    );
  }

  @override
  ConsumerState<SleepGoalDialog> createState() => _SleepGoalDialogState();
}

class _SleepGoalDialogState extends ConsumerState<SleepGoalDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _controller;

  bool _isSaving = false;

  String? _errorMessage;

  static const Color _sage = Color(0xFF789487);

  @override
  void initState() {
    super.initState();

    final currentGoal = ref.read(sleepGoalProvider);

    _controller = TextEditingController(text: _formatGoal(currentGoal));
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  String _formatGoal(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }

    return value.toString();
  }

  double? _parseGoal(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  // =====================================================
  // VALIDATION
  // =====================================================

  String? _validateGoal(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Masukkan target tidur.';
    }

    final goal = _parseGoal(text);

    if (goal == null || !goal.isFinite) {
      return 'Masukkan angka yang valid.';
    }

    if (goal <= 0 || goal > 24) {
      return 'Masukkan durasi lebih dari 0 hingga 24 jam.';
    }

    return null;
  }

  // =====================================================
  // RESET GOAL
  // =====================================================

  void _resetGoal() {
    setState(() {
      _controller.text = _formatGoal(AppConstants.defaultSleepGoal);

      _errorMessage = null;
    });
  }

  // =====================================================
  // SAVE GOAL
  // =====================================================

  Future<void> _saveGoal() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final goal = _parseGoal(_controller.text)!;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await ref.read(sleepGoalSettingsProvider.notifier).setGoal(goal);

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

          const Expanded(child: Text('Target tidur')),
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
                  'Sesuaikan target pencatatan tidur pribadimu.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 24),

                TextFormField(
                  controller: _controller,

                  enabled: !_isSaving,

                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),

                  validator: _validateGoal,

                  decoration: const InputDecoration(
                    labelText: 'Target harian',
                    hintText: 'Contoh: 8',
                    suffixText: 'jam',
                    prefixIcon: Icon(Icons.bedtime_outlined),
                  ),

                  onChanged: (_) {
                    if (_errorMessage != null) {
                      setState(() {
                        _errorMessage = null;
                      });
                    }
                  },
                ),

                const SizedBox(height: 16),

                TextButton.icon(
                  onPressed: _isSaving ? null : _resetGoal,

                  icon: const Icon(Icons.restart_alt_rounded),

                  label: const Text('Kembalikan ke pengaturan awal'),
                ),

                const SizedBox(height: 16),

                Text(
                  'Target ini digunakan untuk pencatatan pribadi '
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
          onPressed: _isSaving ? null : _saveGoal,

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
