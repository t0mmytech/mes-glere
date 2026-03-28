import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';

class MoodSelector extends StatelessWidget {
  final int? value;
  final ValueChanged<int> onChanged;

  const MoodSelector({super.key, this.value, required this.onChanged});

  static const _moods = [
    (1, Icons.sentiment_very_dissatisfied_rounded, 'Terrible', Color(0xFFE57373)),
    (2, Icons.sentiment_dissatisfied_rounded, 'Mal', Color(0xFFFFB74D)),
    (3, Icons.sentiment_neutral_rounded, 'OK', Color(0xFFFFD54F)),
    (4, Icons.sentiment_satisfied_rounded, 'Bien', Color(0xFF81C784)),
    (5, Icons.sentiment_very_satisfied_rounded, 'Super', Color(0xFF4DB6AC)),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: _moods.map((mood) {
        final isSelected = value == mood.$1;
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(mood.$1);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? mood.$4.withOpacity(0.2) : Colors.transparent,
              border: Border.all(
                color: isSelected ? mood.$4 : Colors.transparent,
                width: 2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  mood.$2,
                  size: isSelected ? 40 : 32,
                  color: isSelected ? mood.$4 : AppColors.textLight,
                ),
                const SizedBox(height: 4),
                Text(
                  mood.$3,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isSelected ? mood.$4 : AppColors.textLight,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                        fontSize: 10,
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
