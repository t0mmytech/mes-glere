import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/extensions/datetime_ext.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/soft_card.dart';
import '../providers/dashboard_provider.dart';
import 'widgets/cycle_ring_widget.dart';
import 'widgets/phase_indicator.dart';
import 'widgets/next_period_card.dart';
import 'widgets/quick_log_bar.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.softGradient),
        child: SafeArea(
          child: dashboardState.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.rosePink),
            ),
            error: (error, _) => Center(child: Text('Erreur: $error')),
            data: (data) => _DashboardContent(data: data),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final today = DateTime.now().dateOnly;
          context.push('${AppRoutes.dailyLog}/${today.toDateString()}');
        },
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final DashboardData data;

  const _DashboardContent({required this.data});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'My Cycle',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.rosePink.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
                  ),
                  child: Text(
                    'Jour ${data.currentCycleDay}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.rosePink,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Cycle Ring
          Center(
            child: CycleRingWidget(
              currentDay: data.currentCycleDay,
              cycleLength: data.cycleLength,
              periodLength: data.periodLength,
              phase: data.currentPhase,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Phase indicator
          PhaseIndicator(phase: data.currentPhase),
          const SizedBox(height: AppSpacing.md),

          // Next period card
          NextPeriodCard(daysUntil: data.daysUntilNextPeriod),
          const SizedBox(height: AppSpacing.md),

          // Quick log bar
          QuickLogBar(todayLog: data.todayLog),
          const SizedBox(height: AppSpacing.md),

          // Fertile window info
          if (data.isInFertileWindow)
            SoftCard(
              color: AppColors.softMint.withOpacity(0.2),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: const BoxDecoration(
                      color: AppColors.fertileGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.eco_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fenêtre de fertilité',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          'Vous êtes dans votre période fertile',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
