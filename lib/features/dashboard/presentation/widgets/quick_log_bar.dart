import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/soft_card.dart';
import '../../../logging/domain/daily_log.dart';

class QuickLogBar extends StatelessWidget {
  final DailyLog? todayLog;

  const QuickLogBar({super.key, this.todayLog});

  @override
  Widget build(BuildContext context) {
    final hasLog = todayLog != null;

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Aujourd\'hui',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (hasLog)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softMint.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle,
                          color: AppColors.fertileGreen, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'Saisi',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.fertileGreen,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (hasLog) ...[
            Row(
              children: [
                if (todayLog!.moodScore != null)
                  _QuickInfo(
                    icon: _getMoodIcon(todayLog!.moodScore!),
                    label: _getMoodLabel(todayLog!.moodScore!),
                    color: AppColors.lavender,
                  ),
                if (todayLog!.flowIntensity > 0)
                  _QuickInfo(
                    icon: Icons.water_drop_rounded,
                    label: _getFlowLabel(todayLog!.flowIntensity),
                    color: AppColors.menstrualRed,
                  ),
                if (todayLog!.energyLevel != null)
                  _QuickInfo(
                    icon: Icons.bolt_rounded,
                    label: '${todayLog!.energyLevel}/5',
                    color: AppColors.peach,
                  ),
              ],
            ),
          ] else
            Text(
              'Aucune saisie pour aujourd\'hui',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
        ],
      ),
    );
  }

  IconData _getMoodIcon(int score) {
    switch (score) {
      case 1:
        return Icons.sentiment_very_dissatisfied_rounded;
      case 2:
        return Icons.sentiment_dissatisfied_rounded;
      case 3:
        return Icons.sentiment_neutral_rounded;
      case 4:
        return Icons.sentiment_satisfied_rounded;
      case 5:
        return Icons.sentiment_very_satisfied_rounded;
      default:
        return Icons.sentiment_neutral_rounded;
    }
  }

  String _getMoodLabel(int score) {
    switch (score) {
      case 1:
        return 'Terrible';
      case 2:
        return 'Mal';
      case 3:
        return 'OK';
      case 4:
        return 'Bien';
      case 5:
        return 'Super';
      default:
        return '';
    }
  }

  String _getFlowLabel(int intensity) {
    switch (intensity) {
      case 1:
        return 'Spotting';
      case 2:
        return 'Léger';
      case 3:
        return 'Moyen';
      case 4:
        return 'Abondant';
      default:
        return '';
    }
  }
}

class _QuickInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _QuickInfo({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
