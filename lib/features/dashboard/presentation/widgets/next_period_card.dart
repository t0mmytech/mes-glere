import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/soft_card.dart';

class NextPeriodCard extends StatelessWidget {
  final int daysUntil;

  const NextPeriodCard({super.key, required this.daysUntil});

  @override
  Widget build(BuildContext context) {
    String message;
    if (daysUntil <= 0) {
      message = 'Règles prévues aujourd\'hui';
    } else if (daysUntil == 1) {
      message = 'Prochaines règles demain';
    } else {
      message = 'Prochaines règles dans $daysUntil jours';
    }

    return SoftCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.rosePink.withOpacity(0.2),
            ),
            child: const Icon(
              Icons.calendar_today_rounded,
              color: AppColors.rosePink,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (daysUntil > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: 1 - (daysUntil / 28).clamp(0.0, 1.0),
                        backgroundColor: AppColors.lavender.withOpacity(0.2),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.rosePink,
                        ),
                        minHeight: 6,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (daysUntil > 0) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(
              '$daysUntil',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.rosePink,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}
