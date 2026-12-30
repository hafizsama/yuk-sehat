import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';

import '../../models/sleep_log.dart';
import '../../providers/sleep_provider.dart';

class SleepFormScreen extends ConsumerStatefulWidget {
  final SleepLog? record;

  const SleepFormScreen({super.key, this.record});

  @override
  ConsumerState<SleepFormScreen> createState() => _SleepFormScreenState();
}

class _SleepFormScreenState extends ConsumerState<SleepFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _notesController = TextEditingController();

  DateTime? _sleepTime;
  DateTime? _wakeTime;

  int? _quality;

  bool _isSaving = false;

  static const Color _forest = Color(0xFF24473E);
  static const Color _sage = Color(0xFF789487);
  static const Color _gold = Color(0xFFB58A42);

  bool get _isEditing => widget.record != null;

  static const List<String> _qualityLabels = [
    'Sangat buruk',
    'Buruk',
    'Cukup',
    'Baik',
    'Sangat baik',
  ];

  static const List<IconData> _qualityIcons = [
    Icons.sentiment_very_dissatisfied_rounded,
    Icons.sentiment_dissatisfied_rounded,
    Icons.sentiment_neutral_rounded,
    Icons.sentiment_satisfied_rounded,
    Icons.sentiment_very_satisfied_rounded,
  ];

  @override
  void initState() {
    super.initState();

    final record = widget.record;

    if (record != null) {
      _sleepTime = record.sleepTime.toLocal();
      _wakeTime = record.wakeTime.toLocal();
      _quality = record.quality;

      _notesController.text = record.notes ?? '';
    }
  }

  @override
  void dispose() {
    _notesController.dispose();

    super.dispose();
  }

  // =====================================================
  // SLEEP DURATION
  // =====================================================

  Duration? get _duration {
    final sleep = _sleepTime;
    final wake = _wakeTime;

    if (sleep == null || wake == null) {
      return null;
    }

    if (!wake.isAfter(sleep)) {
      return null;
    }

    return wake.difference(sleep);
  }

  String get _durationText {
    final duration = _duration;

    if (duration == null) {
      return '--';
    }

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    return '$hours jam $minutes menit';
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) {
      return 'Pilih tanggal dan waktu';
    }

    return DateFormat('dd/MM/yyyy, HH:mm').format(dateTime);
  }

  // =====================================================
  // DATE AND TIME PICKER
  // =====================================================

  Future<void> _selectDateTime({required bool isSleepTime}) async {
    final now = DateTime.now();

    final currentValue = isSleepTime
        ? _sleepTime ?? now.subtract(const Duration(hours: 8))
        : _wakeTime ?? now;

    final initialDate = currentValue.isAfter(now) ? now : currentValue;

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: isSleepTime ? 'Pilih tanggal tidur' : 'Pilih tanggal bangun',
    );

    if (selectedDate == null || !mounted) {
      return;
    }

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(currentValue),
      helpText: isSleepTime ? 'Pilih waktu tidur' : 'Pilih waktu bangun',
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (selectedTime == null || !mounted) {
      return;
    }

    final result = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    setState(() {
      if (isSleepTime) {
        _sleepTime = result;
      } else {
        _wakeTime = result;
      }
    });
  }

  // =====================================================
  // SHOW MESSAGE
  // =====================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  // =====================================================
  // SAVE SLEEP RECORD
  // =====================================================

  Future<void> _saveRecord() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final sleep = _sleepTime;
    final wake = _wakeTime;
    final quality = _quality;

    if (sleep == null) {
      _showMessage('Pilih waktu tidur terlebih dahulu.');
      return;
    }

    if (wake == null) {
      _showMessage('Pilih waktu bangun terlebih dahulu.');
      return;
    }

    if (wake.difference(sleep).inMinutes <= 0) {
      _showMessage('Waktu bangun harus setelah waktu tidur.');
      return;
    }

    if (wake.isAfter(DateTime.now())) {
      _showMessage('Waktu bangun tidak boleh melebihi waktu saat ini.');
      return;
    }

    if (quality == null) {
      _showMessage('Pilih kualitas tidur terlebih dahulu.');
      return;
    }

    final notes = _notesController.text.trim();

    final record = SleepLog(
      id: widget.record?.id,
      sleepTime: sleep,
      wakeTime: wake,
      quality: quality,
      notes: notes.isEmpty ? null : notes,
    );

    setState(() {
      _isSaving = true;
    });

    try {
      final notifier = ref.read(sleepLogsProvider.notifier);

      if (_isEditing) {
        final id = widget.record?.id;

        if (id == null) {
          throw StateError('ID catatan tidak tersedia.');
        }

        await notifier.updateSleep(id, record);
      } else {
        await notifier.addSleep(record);
      }

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        'Catatan belum berhasil diproses. Periksa riwayat dan coba kembali.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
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

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit catatan tidur' : 'Catat tidur'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _isEditing
                          ? 'Perbarui informasi tidurmu.'
                          : 'Catat waktu dan kualitas tidurmu.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 24),

                    _buildSleepTimeCard(context),

                    const SizedBox(height: 16),

                    _buildQualityCard(context),

                    const SizedBox(height: 16),

                    _buildNotesCard(context),

                    const SizedBox(height: 24),

                    AppButton(
                      label: _isEditing ? 'Simpan perubahan' : 'Simpan catatan',
                      icon: Icons.save_outlined,
                      isLoading: _isSaving,
                      onPressed: _saveRecord,
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // SLEEP TIME CARD
  // =====================================================

  Widget _buildSleepTimeCard(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Waktu tidur',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Tentukan kapan kamu mulai tidur dan bangun.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final sleepField = _buildDateTimeField(
                context: context,
                label: 'Mulai tidur',
                value: _sleepTime,
                icon: Icons.bedtime_outlined,
                color: _sage,
                onTap: () => _selectDateTime(isSleepTime: true),
              );

              final wakeField = _buildDateTimeField(
                context: context,
                label: 'Bangun tidur',
                value: _wakeTime,
                icon: Icons.wb_sunny_outlined,
                color: _gold,
                onTap: () => _selectDateTime(isSleepTime: false),
              );

              if (constraints.maxWidth >= 520) {
                return Row(
                  children: [
                    Expanded(child: sleepField),
                    const SizedBox(width: 12),
                    Expanded(child: wakeField),
                  ],
                );
              }

              return Column(
                children: [sleepField, const SizedBox(height: 12), wakeField],
              );
            },
          ),

          const SizedBox(height: 20),

          _buildDurationCard(context),
        ],
      ),
    );
  }

  // =====================================================
  // DATE TIME FIELD
  // =====================================================

  Widget _buildDateTimeField({
    required BuildContext context,
    required String label,
    required DateTime? value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _isSaving ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 23),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: theme.textTheme.bodySmall),

                    const SizedBox(height: 4),

                    Text(
                      _formatDateTime(value),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.calendar_today_outlined,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // DURATION CARD
  // =====================================================

  Widget _buildDurationCard(BuildContext context) {
    final theme = Theme.of(context);

    final invalidDuration =
        _sleepTime != null &&
        _wakeTime != null &&
        (_duration == null || _duration!.inMinutes <= 0);

    final color = invalidDuration
        ? theme.colorScheme.error
        : theme.brightness == Brightness.dark
        ? const Color(0xFFA9C9B7)
        : _forest;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.access_time_rounded, color: color, size: 30),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total durasi tidur',
                  style: theme.textTheme.bodyMedium?.copyWith(color: color),
                ),

                const SizedBox(height: 6),

                Text(
                  invalidDuration ? 'Waktu tidak valid' : _durationText,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // QUALITY CARD
  // =====================================================

  Widget _buildQualityCard(BuildContext context) {
    final theme = Theme.of(context);

    final quality = _quality;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kualitas tidur',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Bagaimana kualitas tidur yang kamu rasakan?',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 20),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(5, (index) {
              final value = index + 1;
              final selected = quality == value;

              return ChoiceChip(
                avatar: Icon(_qualityIcons[index], size: 22),
                label: Text('$value'),
                selected: selected,
                showCheckmark: false,
                onSelected: _isSaving
                    ? null
                    : (_) {
                        setState(() {
                          _quality = value;
                        });
                      },
              );
            }),
          ),

          const SizedBox(height: 16),

          Text(
            quality != null
                ? _qualityLabels[quality - 1]
                : 'Pilih kualitas tidur',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // NOTES CARD
  // =====================================================

  Widget _buildNotesCard(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Catatan tambahan',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 16),

          AppTextField(
            controller: _notesController,
            label: 'Catatan (opsional)',
            hint: 'Misalnya, terbangun di tengah malam.',
            prefixIcon: Icons.notes_rounded,
            maxLines: 4,
            enabled: !_isSaving,
            validator: (value) {
              if ((value?.length ?? 0) > 500) {
                return 'Catatan maksimal 500 karakter.';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }
}
