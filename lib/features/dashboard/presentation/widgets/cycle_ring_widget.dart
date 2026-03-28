import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../logging/domain/daily_log.dart';

class CycleRingWidget extends StatefulWidget {
  final int currentDay;
  final int cycleLength;
  final int periodLength;
  final CyclePhase phase;

  const CycleRingWidget({
    super.key,
    required this.currentDay,
    required this.cycleLength,
    required this.periodLength,
    required this.phase,
  });

  @override
  State<CycleRingWidget> createState() => _CycleRingWidgetState();
}

class _CycleRingWidgetState extends State<CycleRingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SizedBox(
          width: 260,
          height: 260,
          child: CustomPaint(
            painter: _CycleRingPainter(
              currentDay: widget.currentDay,
              cycleLength: widget.cycleLength,
              periodLength: widget.periodLength,
              animationValue: _animation.value,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Jour',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  Text(
                    '${widget.currentDay}',
                    style:
                        Theme.of(context).textTheme.headlineLarge?.copyWith(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: _getPhaseColor(widget.phase),
                            ),
                  ),
                  Text(
                    _getPhaseName(widget.phase),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: _getPhaseColor(widget.phase),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getPhaseColor(CyclePhase phase) {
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

  String _getPhaseName(CyclePhase phase) {
    switch (phase) {
      case CyclePhase.menstrual:
        return 'Menstruelle';
      case CyclePhase.follicular:
        return 'Folliculaire';
      case CyclePhase.ovulation:
        return 'Ovulation';
      case CyclePhase.luteal:
        return 'Lutéale';
    }
  }
}

class _CycleRingPainter extends CustomPainter {
  final int currentDay;
  final int cycleLength;
  final int periodLength;
  final double animationValue;

  _CycleRingPainter({
    required this.currentDay,
    required this.cycleLength,
    required this.periodLength,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 16;
    final strokeWidth = 18.0;

    // Background ring
    final bgPaint = Paint()
      ..color = AppColors.lavender.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Phase arcs
    final ovulationDay = cycleLength - 14;
    final phases = [
      _PhaseArc(0, periodLength, AppColors.menstrualRed),
      _PhaseArc(periodLength, ovulationDay - 2, AppColors.follicularPink),
      _PhaseArc(ovulationDay - 2, ovulationDay + 1, AppColors.ovulationPeach),
      _PhaseArc(ovulationDay + 1, cycleLength, AppColors.lutealLavender),
    ];

    for (final phase in phases) {
      final startAngle =
          -pi / 2 + (phase.startDay / cycleLength) * 2 * pi;
      final sweepAngle =
          ((phase.endDay - phase.startDay) / cycleLength) * 2 * pi;

      final paint = Paint()
        ..color = phase.color.withOpacity(0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle * animationValue,
        false,
        paint,
      );
    }

    // Current day indicator
    if (animationValue > 0.5) {
      final dayAngle =
          -pi / 2 + (currentDay / cycleLength) * 2 * pi;
      final dotX = center.dx + radius * cos(dayAngle);
      final dotY = center.dy + radius * sin(dayAngle);

      // Outer glow
      final glowPaint = Paint()
        ..color = AppColors.rosePink.withOpacity(0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(dotX, dotY), 14, glowPaint);

      // Inner dot
      final dotPaint = Paint()
        ..color = AppColors.rosePink
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(dotX, dotY), 8, dotPaint);

      // White center
      final centerDotPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(dotX, dotY), 4, centerDotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CycleRingPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.currentDay != currentDay;
  }
}

class _PhaseArc {
  final int startDay;
  final int endDay;
  final Color color;

  _PhaseArc(this.startDay, this.endDay, this.color);
}
