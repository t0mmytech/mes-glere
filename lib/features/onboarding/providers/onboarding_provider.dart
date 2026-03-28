import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../../core/database/app_database.dart';
import '../domain/user_profile.dart';

class OnboardingState {
  final DateTime? lastPeriodDate;
  final int cycleLength;
  final String? goal;

  const OnboardingState({
    this.lastPeriodDate,
    this.cycleLength = 28,
    this.goal,
  });

  OnboardingState copyWith({
    DateTime? lastPeriodDate,
    int? cycleLength,
    String? goal,
  }) {
    return OnboardingState(
      lastPeriodDate: lastPeriodDate ?? this.lastPeriodDate,
      cycleLength: cycleLength ?? this.cycleLength,
      goal: goal ?? this.goal,
    );
  }
}

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  OnboardingNotifier() : super(const OnboardingState());

  void setLastPeriodDate(DateTime date) {
    state = state.copyWith(lastPeriodDate: date);
  }

  void setCycleLength(int length) {
    state = state.copyWith(cycleLength: length);
  }

  void setGoal(String goal) {
    state = state.copyWith(goal: goal);
  }

  Future<void> completeOnboarding() async {
    final isar = await AppDatabase.instance;
    final profile = UserProfile()
      ..lastPeriodStart = state.lastPeriodDate
      ..usualCycleLength = state.cycleLength
      ..goal = state.goal ?? 'tracking'
      ..onboardingComplete = true;

    await isar.writeTxn(() async {
      await isar.userProfiles.put(profile);
    });
  }
}

final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>(
  (ref) => OnboardingNotifier(),
);
