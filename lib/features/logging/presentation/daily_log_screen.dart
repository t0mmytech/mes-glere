import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/soft_card.dart';
import '../../../shared/widgets/pastel_button.dart';
import '../providers/log_provider.dart';
import '../domain/daily_log.dart';
import 'widgets/mood_selector.dart';
import 'widgets/flow_selector.dart';
import 'widgets/symptom_grid.dart';
import 'widgets/temperature_input.dart';
import 'widgets/notes_input.dart';

class DailyLogScreen extends ConsumerStatefulWidget {
  final DateTime date;

  const DailyLogScreen({super.key, required this.date});

  @override
  ConsumerState<DailyLogScreen> createState() => _DailyLogScreenState();
}

class _DailyLogScreenState extends ConsumerState<DailyLogScreen> {
  int _flowIntensity = 0;
  int? _moodScore;
  List<String> _symptoms = [];
  double? _basalTemperature;
  int? _energyLevel;
  String? _cervicalMucus;
  String _notes = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExistingLog();
  }

  Future<void> _loadExistingLog() async {
    final log = await ref.read(logProvider.notifier).getLog(widget.date);
    if (log != null && mounted) {
      setState(() {
        _flowIntensity = log.flowIntensity;
        _moodScore = log.moodScore;
        _symptoms = List.from(log.symptoms);
        _basalTemperature = log.basalTemperature;
        _energyLevel = log.energyLevel;
        _cervicalMucus = log.cervicalMucus;
        _notes = log.notes ?? '';
      });
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _save() async {
    await ref.read(logProvider.notifier).saveLog(
          date: widget.date,
          flowIntensity: _flowIntensity,
          moodScore: _moodScore,
          symptoms: _symptoms,
          basalTemperature: _basalTemperature,
          energyLevel: _energyLevel,
          cervicalMucus: _cervicalMucus,
          notes: _notes.isEmpty ? null : _notes,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Enregistré avec succès'),
          backgroundColor: AppColors.fertileGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
          ),
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr =
        '${widget.date.day}/${widget.date.month}/${widget.date.year}';

    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.rosePink),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(dateStr),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Flow
            _SectionTitle(title: 'Flux', icon: Icons.water_drop_rounded),
            const SizedBox(height: AppSpacing.sm),
            FlowSelector(
              value: _flowIntensity,
              onChanged: (v) => setState(() => _flowIntensity = v),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Mood
            _SectionTitle(
                title: 'Humeur', icon: Icons.sentiment_satisfied_rounded),
            const SizedBox(height: AppSpacing.sm),
            MoodSelector(
              value: _moodScore,
              onChanged: (v) => setState(() => _moodScore = v),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Energy
            _SectionTitle(title: 'Énergie', icon: Icons.bolt_rounded),
            const SizedBox(height: AppSpacing.sm),
            _EnergySelector(
              value: _energyLevel,
              onChanged: (v) => setState(() => _energyLevel = v),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Symptoms
            _SectionTitle(title: 'Symptômes', icon: Icons.healing_rounded),
            const SizedBox(height: AppSpacing.sm),
            SymptomGrid(
              selected: _symptoms,
              onChanged: (s) => setState(() => _symptoms = s),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Temperature
            _SectionTitle(
                title: 'Température basale', icon: Icons.thermostat_rounded),
            const SizedBox(height: AppSpacing.sm),
            TemperatureInput(
              value: _basalTemperature,
              onChanged: (v) => setState(() => _basalTemperature = v),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Cervical mucus
            _SectionTitle(
                title: 'Glaire cervicale', icon: Icons.opacity_rounded),
            const SizedBox(height: AppSpacing.sm),
            _MucusSelector(
              value: _cervicalMucus,
              onChanged: (v) => setState(() => _cervicalMucus = v),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Notes
            _SectionTitle(title: 'Notes', icon: Icons.notes_rounded),
            const SizedBox(height: AppSpacing.sm),
            NotesInput(
              value: _notes,
              onChanged: (v) => _notes = v,
            ),
            const SizedBox(height: AppSpacing.xl),

            // Save button
            SizedBox(
              width: double.infinity,
              child: PastelButton(
                label: 'Enregistrer',
                onPressed: _save,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.rosePink, size: 20),
        const SizedBox(width: AppSpacing.sm),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class _EnergySelector extends StatelessWidget {
  final int? value;
  final ValueChanged<int> onChanged;

  const _EnergySelector({this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(5, (index) {
        final level = index + 1;
        final isSelected = value == level;
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(level);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? AppColors.peach
                  : AppColors.peach.withOpacity(0.1),
              border: Border.all(
                color: isSelected
                    ? AppColors.peach
                    : AppColors.peach.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.bolt_rounded,
                color: isSelected ? Colors.white : AppColors.peach,
                size: 20 + (index * 2).toDouble(),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _MucusSelector extends StatelessWidget {
  final String? value;
  final ValueChanged<String?> onChanged;

  const _MucusSelector({this.value, required this.onChanged});

  static const _options = [
    ('dry', 'Sec'),
    ('sticky', 'Collant'),
    ('creamy', 'Crémeux'),
    ('watery', 'Aqueux'),
    ('eggWhite', 'Blanc d\'œuf'),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: _options.map((option) {
        final isSelected = value == option.$1;
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(isSelected ? null : option.$1);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.babyBlue
                  : AppColors.babyBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              border: Border.all(
                color: isSelected
                    ? AppColors.babyBlue
                    : AppColors.babyBlue.withOpacity(0.3),
              ),
            ),
            child: Text(
              option.$2,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isSelected ? Colors.white : AppColors.babyBlue,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
