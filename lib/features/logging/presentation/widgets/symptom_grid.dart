import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

class SymptomGrid extends StatelessWidget {
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  const SymptomGrid({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static const _symptoms = [
    ('cramps', 'Crampes', Icons.flash_on_rounded),
    ('headache', 'Maux de tête', Icons.psychology_rounded),
    ('bloating', 'Ballonnements', Icons.circle_outlined),
    ('backPain', 'Mal de dos', Icons.accessibility_new_rounded),
    ('breastTenderness', 'Poitrine', Icons.favorite_rounded),
    ('acne', 'Acné', Icons.face_rounded),
    ('fatigue', 'Fatigue', Icons.battery_1_bar_rounded),
    ('nausea', 'Nausées', Icons.sick_rounded),
    ('insomnia', 'Insomnie', Icons.nightlight_rounded),
    ('cravings', 'Fringales', Icons.restaurant_rounded),
    ('dizziness', 'Vertiges', Icons.sync_rounded),
    ('hotFlashes', 'Bouffées', Icons.whatshot_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: _symptoms.map((symptom) {
        final isSelected = selected.contains(symptom.$1);
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            final updated = List<String>.from(selected);
            if (isSelected) {
              updated.remove(symptom.$1);
            } else {
              updated.add(symptom.$1);
            }
            onChanged(updated);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.rosePink.withOpacity(0.15)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
              border: Border.all(
                color: isSelected
                    ? AppColors.rosePink
                    : AppColors.lavender.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  symptom.$3,
                  size: 16,
                  color: isSelected ? AppColors.rosePink : AppColors.textLight,
                ),
                const SizedBox(width: 6),
                Text(
                  symptom.$2,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isSelected
                            ? AppColors.rosePink
                            : AppColors.textSecondary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
