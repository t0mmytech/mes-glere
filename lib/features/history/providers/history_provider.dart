import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/cycle_calculator.dart';
import '../../dashboard/domain/cycle_record.dart';
import '../../onboarding/domain/user_profile.dart';

class HistoryData {
  final int averageCycleLength;
  final int averagePeriodLength;
  final int totalCycles;
  final List<int> cycleLengths;
  final List<CycleRecord> cycles;

  const HistoryData({
    required this.averageCycleLength,
    required this.averagePeriodLength,
    required this.totalCycles,
    required this.cycleLengths,
    required this.cycles,
  });
}

final historyProvider = FutureProvider<HistoryData>((ref) async {
  final isar = await AppDatabase.instance;

  final profile = await isar.userProfiles.get(0);
  if (profile == null) throw Exception('No profile');

  final cycles = await isar.cycleRecords
      .where()
      .sortByStartDate()
      .findAll();

  final avgCycle = CycleCalculator.getAverageCycleLength(
    cycles: cycles,
    defaultLength: profile.usualCycleLength,
  );

  final avgPeriod = CycleCalculator.getAveragePeriodLength(
    cycles: cycles,
    defaultLength: profile.usualPeriodLength,
  );

  final lengths = cycles
      .where((c) => c.cycleLength != null)
      .map((c) => c.cycleLength!)
      .toList();

  return HistoryData(
    averageCycleLength: avgCycle,
    averagePeriodLength: avgPeriod,
    totalCycles: cycles.length,
    cycleLengths: lengths,
    cycles: cycles,
  );
});
