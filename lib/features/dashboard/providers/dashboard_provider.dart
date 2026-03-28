import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/cycle_calculator.dart';
import '../../../core/extensions/datetime_ext.dart';
import '../../logging/domain/daily_log.dart';
import '../../onboarding/domain/user_profile.dart';
import '../domain/cycle_record.dart';

class DashboardData {
  final int currentCycleDay;
  final int cycleLength;
  final int periodLength;
  final CyclePhase currentPhase;
  final int daysUntilNextPeriod;
  final bool isInFertileWindow;
  final DailyLog? todayLog;
  final PredictionConfidence confidence;

  const DashboardData({
    required this.currentCycleDay,
    required this.cycleLength,
    required this.periodLength,
    required this.currentPhase,
    required this.daysUntilNextPeriod,
    required this.isInFertileWindow,
    this.todayLog,
    required this.confidence,
  });
}

final dashboardProvider = FutureProvider<DashboardData>((ref) async {
  final isar = await AppDatabase.instance;

  // Get user profile
  final profile = await isar.userProfiles.get(0);
  if (profile == null) {
    throw Exception('No user profile found');
  }

  // Get all cycles sorted by start date
  final cycles = await isar.cycleRecords
      .where()
      .sortByStartDate()
      .findAll();

  // Get today's log
  final today = DateTime.now().dateOnly;
  final todayLog = await isar.dailyLogs
      .filter()
      .dateEqualTo(today)
      .findFirst();

  // Calculate values
  final lastPeriodStart = cycles.isNotEmpty
      ? cycles.last.startDate
      : profile.lastPeriodStart ?? DateTime.now();

  final cycleLength = CycleCalculator.getAverageCycleLength(
    cycles: cycles,
    defaultLength: profile.usualCycleLength,
  );

  final periodLength = CycleCalculator.getAveragePeriodLength(
    cycles: cycles,
    defaultLength: profile.usualPeriodLength,
  );

  final currentCycleDay = CycleCalculator.getCurrentCycleDay(lastPeriodStart);

  final currentPhase = CycleCalculator.getCurrentPhase(
    cycleDay: currentCycleDay,
    cycleLength: cycleLength,
    periodLength: periodLength,
  );

  final daysUntilNextPeriod = CycleCalculator.getDaysUntilNextPeriod(
    cycles: cycles,
    profile: profile,
  );

  final fertileWindow = CycleCalculator.calculateFertileWindow(
    cycleStartDate: lastPeriodStart,
    cycleLength: cycleLength,
  );

  final isInFertileWindow = fertileWindow.containsDate(DateTime.now());
  final confidence = CycleCalculator.getPredictionConfidence(cycles);

  return DashboardData(
    currentCycleDay: currentCycleDay,
    cycleLength: cycleLength,
    periodLength: periodLength,
    currentPhase: currentPhase,
    daysUntilNextPeriod: daysUntilNextPeriod,
    isInFertileWindow: isInFertileWindow,
    todayLog: todayLog,
    confidence: confidence,
  );
});
