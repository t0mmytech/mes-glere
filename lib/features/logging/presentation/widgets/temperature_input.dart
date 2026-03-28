import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

class TemperatureInput extends StatelessWidget {
  final double? value;
  final ValueChanged<double?> onChanged;

  const TemperatureInput({super.key, this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
        border: Border.all(color: AppColors.lavender.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.thermostat_rounded,
              color: AppColors.menstrualRed, size: 24),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: TextField(
              decoration: const InputDecoration(
                hintText: '36.5',
                suffixText: '°C',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              controller: TextEditingController(
                text: value?.toStringAsFixed(1) ?? '',
              ),
              onChanged: (text) {
                final parsed = double.tryParse(text);
                onChanged(parsed);
              },
            ),
          ),
        ],
      ),
    );
  }
}
