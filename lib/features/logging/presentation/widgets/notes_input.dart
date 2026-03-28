import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

class NotesInput extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const NotesInput({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
        border: Border.all(color: AppColors.lavender.withOpacity(0.3)),
      ),
      child: TextField(
        decoration: const InputDecoration(
          hintText: 'Ajoutez des notes...',
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(AppSpacing.md),
        ),
        maxLines: 3,
        controller: TextEditingController(text: value),
        onChanged: onChanged,
      ),
    );
  }
}
