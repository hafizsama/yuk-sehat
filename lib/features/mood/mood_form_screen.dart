import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';

import '../../models/mood_log.dart';
import '../../providers/mood_provider.dart';

class MoodFormScreen extends ConsumerStatefulWidget {
  final MoodLog? mood;

  const MoodFormScreen({super.key, this.mood});

  @override
  ConsumerState<MoodFormScreen> createState() => _MoodFormScreenState();
}

class _MoodFormScreenState extends ConsumerState<MoodFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _notesController = TextEditingController();

  int? _selectedMood;

  DateTime _recordedAt = DateTime.now();

  bool _isSaving = false;

  String? _errorMessage;

  bool get _isEditing => widget.mood != null;

  static const Color _forest = Color(0xFF24473E);
  static const Color _sage = Color(0xFF789487);

  // =====================================================
  // MOOD OPTIONS
  // =====================================================

  static const List<IconData> _moodIcons = [
    Icons.sentiment_very_dissatisfied_rounded,
    Icons.sentiment_dissatisfied_rounded,
    Icons.sentiment_neutral_rounded,
    Icons.sentiment_satisfied_rounded,
    Icons.sentiment_very_satisfied_rounded,
  ];

  static const List<Color> _moodColors = [
    Color(0xFFB76E79),
    Color(0xFFBD9474),
    Color(0xFFB5A16B),
    Color(0xFF789487),
    Color(0xFF527D65),
  ];

  // =====================================================
  // INITIALIZATION
  // =====================================================

  @override
  void initState() {
    super.initState();

    final mood = widget.mood;

    if (mood != null) {
      _selectedMood = mood.moodLevel;

      _notesController.text = mood.notes ?? '';

      _recordedAt = mood.recordedAt.toLocal();
    }
  }

  @override
  void dispose() {
    _notesController.dispose();

    super.dispose();
  }

  // =====================================================
  // PICK DATE
  // =====================================================

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,

      initialDate: _recordedAt.isAfter(now) ? now : _recordedAt,

      firstDate: DateTime(2000),

      lastDate: now,
    );

    if (!mounted || selected == null) {
      return;
    }

    setState(() {
      _recordedAt = DateTime(
        selected.year,
        selected.month,
        selected.day,
        _recordedAt.hour,
        _recordedAt.minute,
      );

      _errorMessage = null;
    });
  }

  // =====================================================
  // PICK TIME
  // =====================================================

  Future<void> _pickTime() async {
    final selected = await showTimePicker(
      context: context,

      initialTime: TimeOfDay.fromDateTime(_recordedAt),
    );

    if (!mounted || selected == null) {
      return;
    }

    setState(() {
      _recordedAt = DateTime(
        _recordedAt.year,
        _recordedAt.month,
        _recordedAt.day,
        selected.hour,
        selected.minute,
      );

      _errorMessage = null;
    });
  }

  // =====================================================
  // SAVE MOOD
  // =====================================================

  Future<void> _saveMood() async {
    if (_isSaving) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final selectedMood = _selectedMood;

    if (selectedMood == null) {
      setState(() {
        _errorMessage = 'Pilih suasana hatimu terlebih dahulu.';
      });

      return;
    }

    if (_recordedAt.isAfter(DateTime.now())) {
      setState(() {
        _errorMessage = 'Waktu pencatatan tidak boleh di masa depan.';
      });

      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final notes = _notesController.text.trim();

      final mood = MoodLog(
        id: widget.mood?.id,

        moodLevel: selectedMood,

        notes: notes.isEmpty ? null : notes,

        recordedAt: _recordedAt,
      );

      final notifier = ref.read(moodLogsProvider.notifier);

      if (_isEditing) {
        final id = widget.mood?.id;

        if (id == null) {
          throw StateError('ID catatan tidak tersedia.');
        }

        await notifier.updateMood(id, mood);
      } else {
        await notifier.addMood(mood);
      }

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Catatan gagal disimpan. Silakan coba kembali.';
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
  // BUILD SCREEN
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit suasana hati' : 'Catat suasana hati'),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    Text(
                      'Bagaimana perasaanmu?',

                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Pilih suasana hati yang paling '
                      'menggambarkan perasaanmu.',

                      style: theme.textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 24),

                    _buildMoodSelector(context),

                    const SizedBox(height: 20),

                    _buildDateTimeCard(context),

                    const SizedBox(height: 20),

                    _buildNotesCard(context),

                    if (_errorMessage != null) ...[
                      const SizedBox(height: 16),

                      Text(
                        _errorMessage!,

                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],

                    const SizedBox(height: 24),

                    AppButton(
                      label: _isEditing ? 'Simpan perubahan' : 'Simpan catatan',

                      icon: Icons.check_rounded,

                      onPressed: _saveMood,

                      isLoading: _isSaving,
                    ),

                    const SizedBox(height: 16),

                    Text(
                      'Catatan ini bersifat pribadi dan '
                      'bukan hasil diagnosis kesehatan mental.',

                      textAlign: TextAlign.center,

                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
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
  // MOOD SELECTOR
  // =====================================================

  Widget _buildMoodSelector(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Suasana hati',

            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 18),

          for (int level = 1; level <= 5; level++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),

              child: _buildMoodOption(context, level),
            ),
        ],
      ),
    );
  }

  Widget _buildMoodOption(BuildContext context, int level) {
    final theme = Theme.of(context);

    final selected = _selectedMood == level;

    final color = _moodColors[level - 1];

    return Material(
      color: selected
          ? color.withValues(alpha: 0.14)
          : theme.colorScheme.surfaceContainerLow,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),

        side: BorderSide(
          color: selected ? color : theme.colorScheme.outlineVariant,
        ),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: _isSaving
            ? null
            : () {
                setState(() {
                  _selectedMood = level;
                  _errorMessage = null;
                });
              },

        child: Padding(
          padding: const EdgeInsets.all(14),

          child: Row(
            children: [
              Icon(_moodIcons[level - 1], size: 34, color: color),

              const SizedBox(width: 14),

              Expanded(
                child: Text(
                  moodLabel(level),

                  style: theme.textTheme.titleMedium,
                ),
              ),

              if (selected)
                Icon(Icons.check_circle_rounded, color: color)
              else
                Icon(
                  Icons.radio_button_unchecked,
                  color: theme.colorScheme.outline,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // DATE AND TIME CARD
  // =====================================================

  Widget _buildDateTimeCard(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Waktu pencatatan',

            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 12),

          ListTile(
            contentPadding: EdgeInsets.zero,

            leading: const Icon(Icons.calendar_today_outlined, color: _sage),

            title: const Text('Tanggal'),

            subtitle: Text(DateFormat('dd/MM/yyyy').format(_recordedAt)),

            trailing: const Icon(Icons.chevron_right_rounded, color: _forest),

            onTap: _isSaving ? null : _pickDate,
          ),

          const Divider(),

          ListTile(
            contentPadding: EdgeInsets.zero,

            leading: const Icon(Icons.access_time_rounded, color: _sage),

            title: const Text('Waktu'),

            subtitle: Text(DateFormat('HH:mm').format(_recordedAt)),

            trailing: const Icon(Icons.chevron_right_rounded, color: _forest),

            onTap: _isSaving ? null : _pickTime,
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
            'Catatan pribadi',

            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 14),

          AppTextField(
            controller: _notesController,

            label: 'Catatan (opsional)',

            hint: 'Apa yang kamu rasakan hari ini?',

            prefixIcon: Icons.notes_rounded,

            maxLines: 5,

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
