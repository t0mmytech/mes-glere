import 'package:isar/isar.dart';

part 'cycle_record.g.dart';

@collection
class CycleRecord {
  Id id = Isar.autoIncrement;

  late DateTime startDate;
  DateTime? endDate;
  int? cycleLength;
  int? periodLength;
  DateTime? ovulationDate;
  bool isCurrent = false;

  @Index()
  int get startEpoch => startDate.millisecondsSinceEpoch;
}
