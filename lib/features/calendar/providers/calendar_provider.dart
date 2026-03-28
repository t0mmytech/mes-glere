import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/cycle_calculator.dart';
import '../../../core/extensions/datetime_ext.dart';
import '../../logging/domain/daily_log.dart';
import '../../dashboard/domain/cycle_record.dart';
import '../../onboarding/domain/user_profile.dart';

class CalendarData {
  final Set<DateTime> flowDays;
  final Set<DateTime> fertileDays;
  final DateTime? ovulationDay;
  final Set<DateTime> predictedPeriodDays;

  const CalendarData({
    required this.flowDays,
    required this.fertileDays,
    this.ovulationDay,
    required this.predictedPeriodDays,
  });
}

final calendarProvider = FutureProvider<CalendarData>((ref) async {
  final isar = await AppDatabase.instance;

  final profile = await isar.userProfiles.get(0);
  if (profile == null) throw Exception('No profile');

  // Get all logs with flow
  final flowLogs = await isar.dailyLogs
      .filter()
      .flowIntensityGreaterThan(0)
      .findAll();

  final flowDays = flowLogs.map((l) => l.date.dateOnly).toSet();

  // Get cycles
  final cycles = await isar.cycleRecords
      .where()
      .sortByStartDate()
      .findAll();

  // Calculate fertile window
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

  final fertileWindow = CycleCalculator.calculateFertileWindow(
    cycleStartDate: lastPeriodStart,
    cycleLength: cycleLength,
  );

  final fertileDays = <DateTime>{};
  var day = fertileWindow.start;
  while (!day.isAfter(fertileWindow.end)) {
    fertileDays.add(day.dateOnly);
    day = day.add(const Duration(days: 1));
  }

  // Predicted next period days
  final nextPeriodStart = CycleCalculator.predictNextPeriod(
    cycles: cycles,
    profile: profile,
  );

  final predictedPeriodDays = <DateTime>{};
  for (int i = 0; i < periodLength; i++) {
    predictedPeriodDays.add(
      nextPeriodStart.add(Duration(days: i)).dateOnly,
    );
  }

  return CalendarData(
    flowDays: flowDays,
    fertileDays: fertileDays,
    ovulationDay: fertileWindow.ovulationDate.dateOnly,
    predictedPeriodDays: predictedPeriodDays,
  );
});
