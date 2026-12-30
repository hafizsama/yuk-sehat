import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';

import '../../models/activity_log.dart';
import '../../providers/activity_provider.dart';

class ActivityFormScreen extends ConsumerStatefulWidget {
  final ActivityLog? record;

  const ActivityFormScreen({super.key, this.record});

  @override
  ConsumerState<ActivityFormScreen> createState() => _ActivityFormScreenState();
}

class _ActivityFormScreenState extends ConsumerState<ActivityFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _customTypeController = TextEditingController();

  final _durationController = TextEditingController();

  final _stepsController = TextEditingController();

  final _caloriesController = TextEditingController();

  final _notesController = TextEditingController();

  String? _selectedType;

  DateTime _recordedAt = DateTime.now();

  bool _isSaving = false;

  static const Color _sage = Color(0xFF789487);

  static const List<String> _activityTypes = [
    'Berjalan kaki',
    'Berlari',
    'Bersepeda',
    'Fitness',
    'Yoga',
    'Berenang',
    'Sepak bola',
    'Badminton',
    'Lainnya',
  ];

  bool get _isEditing => widget.record != null;

  bool get _isCustomType => _selectedType == 'Lainnya';

  // =====================================================
  // INITIAL STATE
  // =====================================================

  @override
  void initState() {
    super.initState();

    final record = widget.record;

    if (record != null) {
      if (_activityTypes.contains(record.activityType) &&
          record.activityType != 'Lainnya') {
        _selectedType = record.activityType;
      } else {
        _selectedType = 'Lainnya';

        _customTypeController.text = record.activityType;
      }

      _durationController.text = record.durationMinutes.toString();

      _stepsController.text = record.steps?.toString() ?? '';

      _caloriesController.text = record.calories?.toString() ?? '';

      _notesController.text = record.notes ?? '';

      _recordedAt = record.recordedAt.toLocal();
    }
  }

  @override
  void dispose() {
    _customTypeController.dispose();
    _durationController.dispose();
    _stepsController.dispose();
    _caloriesController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  // =====================================================
  // PARSE DECIMAL
  // =====================================================

  double? _parseDouble(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  // =====================================================
  // VALIDATE DURATION
  // =====================================================

  String? _validateDuration(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Masukkan durasi aktivitas.';
    }

    final duration = int.tryParse(text);

    if (duration == null || duration <= 0 || duration > 1440) {
      return 'Masukkan durasi 1–1440 menit.';
    }

    return null;
  }

  // =====================================================
  // VALIDATE STEPS
  // =====================================================

  String? _validateSteps(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return null;
    }

    final steps = int.tryParse(text);

    if (steps == null || steps < 0) {
      return 'Masukkan jumlah langkah yang valid.';
    }

    return null;
  }

  // =====================================================
  // VALIDATE CALORIES
  // =====================================================

  String? _validateCalories(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return null;
    }

    final calories = _parseDouble(text);

    if (calories == null || !calories.isFinite || calories < 0) {
      return 'Masukkan jumlah kalori yang valid.';
    }

    return null;
  }

  // =====================================================
  // VALIDATE CUSTOM TYPE
  // =====================================================

  String? _validateCustomType(String? value) {
    if (!_isCustomType) {
      return null;
    }

    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Masukkan nama aktivitas.';
    }

    if (text.length > 60) {
      return 'Nama aktivitas maksimal 60 karakter.';
    }

    return null;
  }

  // =====================================================
  // SELECT DATE AND TIME
  // =====================================================

  Future<void> _selectDateTime() async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,

      initialDate: _recordedAt.isAfter(now) ? now : _recordedAt,

      firstDate: DateTime(1900),

      lastDate: now,

      helpText: 'Pilih tanggal aktivitas',
    );

    if (selectedDate == null || !mounted) {
      return;
    }

    final selectedTime = await showTimePicker(
      context: context,

      initialTime: TimeOfDay.fromDateTime(_recordedAt),

      helpText: 'Pilih waktu aktivitas',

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

    setState(() {
      _recordedAt = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedTime.hour,
        selectedTime.minute,
      );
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
  // SAVE ACTIVITY
  // =====================================================

  Future<void> _saveActivity() async {
    if (_isSaving) return;

    if (_selectedType == null) {
      _showMessage('Pilih jenis aktivitas terlebih dahulu.');

      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_recordedAt.isAfter(DateTime.now())) {
      _showMessage('Waktu aktivitas tidak boleh di masa depan.');

      return;
    }

    final activityType = _isCustomType
        ? _customTypeController.text.trim()
        : _selectedType!;

    final stepsText = _stepsController.text.trim();

    final caloriesText = _caloriesController.text.trim();

    final notes = _notesController.text.trim();

    final activity = ActivityLog(
      id: widget.record?.id,

      activityType: activityType,

      durationMinutes: int.parse(_durationController.text.trim()),

      steps: stepsText.isEmpty ? null : int.parse(stepsText),

      calories: caloriesText.isEmpty ? null : _parseDouble(caloriesText),

      notes: notes.isEmpty ? null : notes,

      recordedAt: _recordedAt,
    );

    setState(() {
      _isSaving = true;
    });

    try {
      final notifier = ref.read(activityLogsProvider.notifier);

      if (_isEditing) {
        final id = widget.record?.id;

        if (id == null) {
          throw StateError('ID aktivitas tidak tersedia.');
        }

        await notifier.updateActivity(id, activity);
      } else {
        await notifier.addActivity(activity);
      }

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      _showMessage('Aktivitas gagal disimpan. Silakan coba kembali.');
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
        title: Text(_isEditing ? 'Edit aktivitas' : 'Catat aktivitas'),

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
                          ? 'Perbarui catatan aktivitas fisikmu.'
                          : 'Catat aktivitas fisik yang telah kamu lakukan.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 24),

                    _buildActivityTypeCard(context),

                    const SizedBox(height: 16),

                    _buildActivityDetailsCard(context),

                    const SizedBox(height: 16),

                    _buildNotesCard(context),

                    const SizedBox(height: 24),

                    AppButton(
                      label: _isEditing
                          ? 'Simpan perubahan'
                          : 'Simpan aktivitas',

                      icon: Icons.save_outlined,

                      isLoading: _isSaving,

                      onPressed: _saveActivity,
                    ),

                    const SizedBox(height: 20),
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
  // ACTIVITY TYPE CARD
  // =====================================================

  Widget _buildActivityTypeCard(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Jenis aktivitas',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Pilih aktivitas yang telah kamu lakukan.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 20),

          Wrap(
            spacing: 8,
            runSpacing: 8,

            children: _activityTypes.map((type) {
              final selected = _selectedType == type;

              return ChoiceChip(
                label: Text(type),

                selected: selected,

                onSelected: _isSaving
                    ? null
                    : (_) {
                        setState(() {
                          _selectedType = type;
                        });
                      },
              );
            }).toList(),
          ),

          if (_isCustomType) ...[
            const SizedBox(height: 20),

            AppTextField(
              controller: _customTypeController,

              label: 'Nama aktivitas',

              hint: 'Contoh: Senam',

              prefixIcon: Icons.edit_outlined,

              enabled: !_isSaving,

              validator: _validateCustomType,
            ),
          ],
        ],
      ),
    );
  }

  // =====================================================
  // ACTIVITY DETAILS CARD
  // =====================================================

  Widget _buildActivityDetailsCard(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Detail aktivitas',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 20),

          AppTextField(
            controller: _durationController,

            label: 'Durasi (menit)',

            hint: 'Contoh: 30',

            prefixIcon: Icons.timer_outlined,

            keyboardType: TextInputType.number,

            enabled: !_isSaving,

            validator: _validateDuration,
          ),

          const SizedBox(height: 16),

          LayoutBuilder(
            builder: (context, constraints) {
              final stepsField = AppTextField(
                controller: _stepsController,

                label: 'Jumlah langkah (opsional)',

                hint: 'Contoh: 3500',

                prefixIcon: Icons.directions_walk_rounded,

                keyboardType: TextInputType.number,

                enabled: !_isSaving,

                validator: _validateSteps,
              );

              final caloriesField = AppTextField(
                controller: _caloriesController,

                label: 'Kalori (kcal, opsional)',

                hint: 'Jika diketahui',

                prefixIcon: Icons.local_fire_department_outlined,

                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),

                enabled: !_isSaving,

                validator: _validateCalories,
              );

              if (constraints.maxWidth >= 520) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Expanded(child: stepsField),

                    const SizedBox(width: 12),

                    Expanded(child: caloriesField),
                  ],
                );
              }

              return Column(
                children: [
                  stepsField,

                  const SizedBox(height: 16),

                  caloriesField,
                ],
              );
            },
          ),

          const SizedBox(height: 12),

          Text(
            'Masukkan langkah untuk sesi ini dan '
            'kalori hanya jika informasinya diketahui.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 20),

          _buildDateTimeField(context),
        ],
      ),
    );
  }

  // =====================================================
  // DATE TIME FIELD
  // =====================================================

  Widget _buildDateTimeField(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),

        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: _isSaving ? null : _selectDateTime,

        child: Padding(
          padding: const EdgeInsets.all(14),

          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,

                decoration: BoxDecoration(
                  color: _sage.withValues(alpha: 0.12),

                  borderRadius: BorderRadius.circular(12),
                ),

                child: const Icon(
                  Icons.calendar_today_outlined,
                  color: _sage,
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text('Waktu aktivitas', style: theme.textTheme.bodySmall),

                    const SizedBox(height: 4),

                    Text(
                      DateFormat('dd/MM/yyyy, HH:mm').format(_recordedAt),

                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.chevron_right_rounded,

                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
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

            hint: 'Tulis catatan mengenai aktivitasmu.',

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
