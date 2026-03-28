import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

class FlowSelector extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const FlowSelector({super.key, required this.value, required this.onChanged});

  static const _flows = [
    (0, 'Aucun', 0.0),
    (1, 'Spotting', 0.2),
    (2, 'Léger', 0.4),
    (3, 'Moyen', 0.7),
    (4, 'Abondant', 1.0),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: _flows.map((flow) {
        final isSelected = value == flow.$1;
        final dropColor = flow.$1 == 0
            ? AppColors.textLight
            : AppColors.menstrualRed.withOpacity(flow.$3);

        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(flow.$1);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 60,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.menstrualRed.withOpacity(0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
              border: Border.all(
                color: isSelected
                    ? AppColors.menstrualRed
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  flow.$1 == 0
                      ? Icons.not_interested_rounded
                      : Icons.water_drop_rounded,
                  size: isSelected ? 32 : 26,
                  color: isSelected ? AppColors.menstrualRed : dropColor,
                ),
                const SizedBox(height: 4),
                Text(
                  flow.$2,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 9,
                        color: isSelected
                            ? AppColors.menstrualRed
                            : AppColors.textLight,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
