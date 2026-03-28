import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_router.dart';
import '../providers/onboarding_provider.dart';
import '../../../shared/widgets/pastel_button.dart';
import '../../../shared/widgets/animated_page_indicator.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _completeOnboarding() {
    ref.read(onboardingProvider.notifier).completeOnboarding();
    context.go(AppRoutes.pinSetup);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingProvider);
    final l10n = _getL10n(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) {
                  setState(() => _currentPage = page);
                },
                children: [
                  _WelcomePage(),
                  _LastPeriodPage(
                    selectedDate: state.lastPeriodDate,
                    onDateSelected: (date) {
                      ref
                          .read(onboardingProvider.notifier)
                          .setLastPeriodDate(date);
                    },
                  ),
                  _CycleLengthPage(
                    cycleLength: state.cycleLength,
                    onChanged: (length) {
                      ref
                          .read(onboardingProvider.notifier)
                          .setCycleLength(length);
                    },
                  ),
                  _GoalPage(
                    selectedGoal: state.goal,
                    onGoalSelected: (goal) {
                      ref.read(onboardingProvider.notifier).setGoal(goal);
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  AnimatedPageIndicator(
                    currentPage: _currentPage,
                    pageCount: 4,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: PastelButton(
                      onPressed: _canProceed(state) ? _nextPage : null,
                      label: _currentPage == 3
                          ? 'Commencer'
                          : 'Suivant',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _canProceed(OnboardingState state) {
    switch (_currentPage) {
      case 0:
        return true;
      case 1:
        return state.lastPeriodDate != null;
      case 2:
        return true; // Cycle length always has a default
      case 3:
        return state.goal != null;
      default:
        return false;
    }
  }

  // Placeholder - will use generated l10n
  dynamic _getL10n(BuildContext context) => null;
}

class _WelcomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Lottie animation placeholder
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient,
            ),
            child: const Icon(
              Icons.favorite_rounded,
              size: 80,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Bienvenue sur My Cycle',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Votre compagnon de suivi menstruel',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _LastPeriodPage extends StatelessWidget {
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  const _LastPeriodPage({
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.calendar_today_rounded,
            size: 60,
            color: AppColors.rosePink,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Quand ont commencé vos dernières règles ?',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          GestureDetector(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: selectedDate ?? DateTime.now(),
                firstDate:
                    DateTime.now().subtract(const Duration(days: 90)),
                lastDate: DateTime.now(),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: AppColors.rosePink,
                        onPrimary: Colors.white,
                        surface: AppColors.surface,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (date != null) onDateSelected(date);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
                border: Border.all(
                  color: selectedDate != null
                      ? AppColors.rosePink
                      : AppColors.lavender.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.calendar_month, color: AppColors.rosePink),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    selectedDate != null
                        ? '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'
                        : 'Sélectionner une date',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CycleLengthPage extends StatelessWidget {
  final int cycleLength;
  final ValueChanged<int> onChanged;

  const _CycleLengthPage({
    required this.cycleLength,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.loop_rounded,
            size: 60,
            color: AppColors.lavender,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Quelle est la durée habituelle de votre cycle ?',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            '$cycleLength jours',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: AppColors.rosePink,
                ),
          ),
          const SizedBox(height: AppSpacing.md),
          Slider(
            value: cycleLength.toDouble(),
            min: 21,
            max: 40,
            divisions: 19,
            activeColor: AppColors.rosePink,
            inactiveColor: AppColors.lavender.withOpacity(0.3),
            onChanged: (value) => onChanged(value.round()),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('21', style: Theme.of(context).textTheme.bodySmall),
              Text('28 (moyen)',
                  style: Theme.of(context).textTheme.bodySmall),
              Text('40', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoalPage extends StatelessWidget {
  final String? selectedGoal;
  final ValueChanged<String> onGoalSelected;

  const _GoalPage({
    required this.selectedGoal,
    required this.onGoalSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Quel est votre objectif ?',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          _GoalCard(
            icon: Icons.track_changes_rounded,
            title: 'Suivi du cycle',
            description: 'Suivre mes règles et symptômes',
            color: AppColors.rosePink,
            isSelected: selectedGoal == 'tracking',
            onTap: () => onGoalSelected('tracking'),
          ),
          const SizedBox(height: AppSpacing.md),
          _GoalCard(
            icon: Icons.child_friendly_rounded,
            title: 'Conception',
            description: 'Identifier ma fenêtre de fertilité',
            color: AppColors.softMint,
            isSelected: selectedGoal == 'conception',
            onTap: () => onGoalSelected('conception'),
          ),
          const SizedBox(height: AppSpacing.md),
          _GoalCard(
            icon: Icons.shield_rounded,
            title: 'Contraception naturelle',
            description: 'Éviter les jours fertiles',
            color: AppColors.lavender,
            isSelected: selectedGoal == 'contraception',
            onTap: () => onGoalSelected('contraception'),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _GoalCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(
            color: isSelected ? color : AppColors.lavender.withOpacity(0.2),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: color, size: 28),
          ],
        ),
      ),
    );
  }
}
