import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../../core/database/app_database.dart';
import '../../../core/extensions/datetime_ext.dart';
import '../domain/daily_log.dart';
import '../../dashboard/domain/cycle_record.dart';

class LogNotifier extends StateNotifier<AsyncValue<void>> {
  LogNotifier() : super(const AsyncData(null));

  Future<DailyLog?> getLog(DateTime date) async {
    final isar = await AppDatabase.instance;
    final normalized = date.dateOnly;
    return await isar.dailyLogs
        .filter()
        .dateEqualTo(normalized)
        .findFirst();
  }

  Future<void> saveLog({
    required DateTime date,
    required int flowIntensity,
    int? moodScore,
    List<String> symptoms = const [],
    double? basalTemperature,
    int? energyLevel,
    String? cervicalMucus,
    String? notes,
  }) async {
    final isar = await AppDatabase.instance;
    final normalized = date.dateOnly;

    // Find existing log or create new
    var log = await isar.dailyLogs
        .filter()
        .dateEqualTo(normalized)
        .findFirst();

    if (log == null) {
      log = DailyLog()..date = normalized;
    }

    log
      ..flowIntensity = flowIntensity
      ..moodScore = moodScore
      ..symptoms = symptoms
      ..basalTemperature = basalTemperature
      ..energyLevel = energyLevel
      ..cervicalMucus = cervicalMucus
      ..notes = notes;

    await isar.writeTxn(() async {
      await isar.dailyLogs.put(log!);
    });

    // Auto-detect period start
    if (flowIntensity > 0) {
      await _checkAndUpdateCycle(isar, normalized);
    }
  }

  Future<void> _checkAndUpdateCycle(Isar isar, DateTime date) async {
    // Check if there's already a current cycle containing this date
    final currentCycle = await isar.cycleRecords
        .filter()
        .isCurrentEqualTo(true)
        .findFirst();

    if (currentCycle == null) {
      // No current cycle - create one
      final newCycle = CycleRecord()
        ..startDate = date
        ..isCurrent = true;

      await isar.writeTxn(() async {
        await isar.cycleRecords.put(newCycle);
      });
      return;
    }

    // Check if this flow log is far enough from current cycle start
    // to be considered a new cycle (gap of no-flow days)
    final daysSinceStart = date.difference(currentCycle.startDate).inDays;

    if (daysSinceStart > 15) {
      // Check for gap of no-flow days between current cycle and this date
      final logsInBetween = await isar.dailyLogs
          .filter()
          .dateGreaterThan(currentCycle.startDate)
          .dateLessThan(date)
          .flowIntensityGreaterThan(0)
          .findAll();

      // If there's a gap of at least 5 no-flow days, this is a new cycle
      if (logsInBetween.isEmpty || _hasFlowGap(logsInBetween, date)) {
        // Close current cycle
        currentCycle
          ..isCurrent = false
          ..cycleLength = daysSinceStart
          ..endDate = _findPeriodEnd(logsInBetween, currentCycle.startDate);

        // Count period days
        final periodLogs = await isar.dailyLogs
            .filter()
            .dateGreaterThan(
                currentCycle.startDate.subtract(const Duration(days: 1)))
            .flowIntensityGreaterThan(0)
            .sortByDate()
            .findAll();

        if (periodLogs.isNotEmpty) {
          currentCycle.periodLength = periodLogs.length;
        }

        // Create new cycle
        final newCycle = CycleRecord()
          ..startDate = date
          ..isCurrent = true;

        await isar.writeTxn(() async {
          await isar.cycleRecords.put(currentCycle);
          await isar.cycleRecords.put(newCycle);
        });
      }
    }
  }

  bool _hasFlowGap(List<DailyLog> logs, DateTime endDate) {
    if (logs.isEmpty) return true;

    final sorted = List<DailyLog>.from(logs)
      ..sort((a, b) => a.date.compareTo(b.date));

    final lastFlowDate = sorted.last.date;
    return endDate.difference(lastFlowDate).inDays >= 5;
  }

  DateTime? _findPeriodEnd(List<DailyLog> logs, DateTime cycleStart) {
    final sorted = logs
        .where((l) =>
            l.date.difference(cycleStart).inDays < 10 &&
            l.flowIntensity > 0)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return sorted.isNotEmpty ? sorted.last.date : null;
  }
}

final logProvider = StateNotifierProvider<LogNotifier, AsyncValue<void>>(
  (ref) => LogNotifier(),
);
