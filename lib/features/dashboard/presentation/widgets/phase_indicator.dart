import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../shared/widgets/soft_card.dart';
import '../../../logging/domain/daily_log.dart';

class PhaseIndicator extends StatelessWidget {
  final CyclePhase phase;

  const PhaseIndicator({super.key, required this.phase});

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _getColor().withOpacity(0.2),
            ),
            child: Icon(_getIcon(), color: _getColor(), size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getName(),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  _getDescription(),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getColor() {
    switch (phase) {
      case CyclePhase.menstrual:
        return AppColors.menstrualRed;
      case CyclePhase.follicular:
        return AppColors.follicularPink;
      case CyclePhase.ovulation:
        return AppColors.ovulationPeach;
      case CyclePhase.luteal:
        return AppColors.lutealLavender;
    }
  }

  IconData _getIcon() {
    switch (phase) {
      case CyclePhase.menstrual:
        return Icons.water_drop_rounded;
      case CyclePhase.follicular:
        return Icons.local_florist_rounded;
      case CyclePhase.ovulation:
        return Icons.egg_rounded;
      case CyclePhase.luteal:
        return Icons.nightlight_round;
    }
  }

  String _getName() {
    switch (phase) {
      case CyclePhase.menstrual:
        return 'Phase menstruelle';
      case CyclePhase.follicular:
        return 'Phase folliculaire';
      case CyclePhase.ovulation:
        return 'Ovulation';
      case CyclePhase.luteal:
        return 'Phase lutéale';
    }
  }

  String _getDescription() {
    switch (phase) {
      case CyclePhase.menstrual:
        return 'Repos et régénération';
      case CyclePhase.follicular:
        return 'Énergie en hausse';
      case CyclePhase.ovulation:
        return 'Pic de fertilité';
      case CyclePhase.luteal:
        return 'Préparation au cycle suivant';
    }
  }
}
