import 'dart:math';
import '../../features/dashboard/domain/cycle_record.dart';
import '../../features/logging/domain/daily_log.dart';
import '../../features/onboarding/domain/user_profile.dart';

class CycleCalculator {
  /// Calculate the predicted next period start date
  static DateTime predictNextPeriod({
    required List<CycleRecord> cycles,
    required UserProfile profile,
  }) {
    final averageLength = getAverageCycleLength(
      cycles: cycles,
      defaultLength: profile.usualCycleLength,
    );

    final lastCycleStart = cycles.isNotEmpty
        ? cycles.last.startDate
        : profile.lastPeriodStart ?? DateTime.now();

    return lastCycleStart.add(Duration(days: averageLength));
  }

  /// Calculate average cycle length using weighted moving average
  /// More recent cycles are weighted higher
  static int getAverageCycleLength({
    required List<CycleRecord> cycles,
    required int defaultLength,
  }) {
    final validCycles =
        cycles.where((c) => c.cycleLength != null).toList();

    if (validCycles.length < 2) return defaultLength;

    final recent = validCycles.length > 6
        ? validCycles.sublist(validCycles.length - 6)
        : validCycles;

    const weights = [1, 1, 2, 2, 3, 3];
    double weightedSum = 0;
    int totalWeight = 0;

    for (int i = 0; i < recent.length; i++) {
      final weight = weights[i];
      weightedSum += recent[i].cycleLength! * weight;
      totalWeight += weight;
    }

    return (weightedSum / totalWeight).round();
  }

  /// Get current cycle day (1-based)
  static int getCurrentCycleDay(DateTime lastPeriodStart) {
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);
    final normalizedStart = DateTime(
      lastPeriodStart.year,
      lastPeriodStart.month,
      lastPeriodStart.day,
    );
    return normalizedToday.difference(normalizedStart).inDays + 1;
  }

  /// Get days until next period
  static int getDaysUntilNextPeriod({
    required List<CycleRecord> cycles,
    required UserProfile profile,
  }) {
    final nextPeriod = predictNextPeriod(cycles: cycles, profile: profile);
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);
    final normalizedNext = DateTime(
      nextPeriod.year,
      nextPeriod.month,
      nextPeriod.day,
    );
    return normalizedNext.difference(normalizedToday).inDays;
  }

  /// Determine current cycle phase
  static CyclePhase getCurrentPhase({
    required int cycleDay,
    required int cycleLength,
    required int periodLength,
  }) {
    final ovulationDay = cycleLength - 14;

    if (cycleDay <= periodLength) {
      return CyclePhase.menstrual;
    } else if (cycleDay < ovulationDay - 2) {
      return CyclePhase.follicular;
    } else if (cycleDay <= ovulationDay + 1) {
      return CyclePhase.ovulation;
    } else {
      return CyclePhase.luteal;
    }
  }

  /// Calculate fertile window
  static FertileWindow calculateFertileWindow({
    required DateTime cycleStartDate,
    required int cycleLength,
  }) {
    final ovulationDay = cycleLength - 14;
    final ovulationDate = cycleStartDate.add(Duration(days: ovulationDay - 1));
    final fertileStart = ovulationDate.subtract(const Duration(days: 5));
    final fertileEnd = ovulationDate.add(const Duration(days: 1));

    return FertileWindow(
      start: fertileStart,
      end: fertileEnd,
      ovulationDate: ovulationDate,
    );
  }

  /// Detect ovulation from basal body temperature data
  /// Looks for a sustained temperature rise (3 days above previous 6 baseline)
  static DateTime? detectOvulationFromBBT(List<DailyLog> logs) {
    final withTemp = logs
        .where((l) => l.basalTemperature != null)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    if (withTemp.length < 9) return null; // Need at least 6 baseline + 3 rise

    for (int i = 6; i <= withTemp.length - 3; i++) {
      // Calculate baseline from previous 6 readings
      double baselineSum = 0;
      for (int j = i - 6; j < i; j++) {
        baselineSum += withTemp[j].basalTemperature!;
      }
      final baseline = baselineSum / 6;

      // Check if next 3 readings are all above baseline + 0.1
      bool allAbove = true;
      for (int j = i; j < i + 3; j++) {
        if (withTemp[j].basalTemperature! <= baseline + 0.1) {
          allAbove = false;
          break;
        }
      }

      if (allAbove) {
        // Ovulation was likely the day before the rise
        return withTemp[i].date.subtract(const Duration(days: 1));
      }
    }

    return null;
  }

  /// Calculate prediction confidence based on cycle regularity
  static PredictionConfidence getPredictionConfidence(
      List<CycleRecord> cycles) {
    if (cycles.length < 3) return PredictionConfidence.low;

    final recent = cycles.length > 6
        ? cycles.sublist(cycles.length - 6)
        : cycles;

    final lengths = recent
        .where((c) => c.cycleLength != null)
        .map((c) => c.cycleLength!)
        .toList();

    if (lengths.length < 3) return PredictionConfidence.low;

    final mean = lengths.reduce((a, b) => a + b) / lengths.length;
    final variance =
        lengths.map((l) => pow(l - mean, 2)).reduce((a, b) => a + b) /
            lengths.length;
    final stdDev = sqrt(variance);

    if (stdDev <= 2) return PredictionConfidence.high;
    if (stdDev <= 4) return PredictionConfidence.medium;
    return PredictionConfidence.low;
  }

  /// Get average period length
  static int getAveragePeriodLength({
    required List<CycleRecord> cycles,
    required int defaultLength,
  }) {
    final withPeriod =
        cycles.where((c) => c.periodLength != null).toList();
    if (withPeriod.isEmpty) return defaultLength;

    final sum =
        withPeriod.map((c) => c.periodLength!).reduce((a, b) => a + b);
    return (sum / withPeriod.length).round();
  }
}

class FertileWindow {
  final DateTime start;
  final DateTime end;
  final DateTime ovulationDate;

  const FertileWindow({
    required this.start,
    required this.end,
    required this.ovulationDate,
  });

  bool containsDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final normalizedStart = DateTime(start.year, start.month, start.day);
    final normalizedEnd = DateTime(end.year, end.month, end.day);
    return !normalized.isBefore(normalizedStart) &&
        !normalized.isAfter(normalizedEnd);
  }
}

enum PredictionConfidence {
  low,
  medium,
  high,
}
