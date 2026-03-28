import 'package:isar/isar.dart';

part 'medication_reminder.g.dart';

@collection
class MedicationReminder {
  Id id = Isar.autoIncrement;

  late String name;
  late String time; // HH:mm format
  List<int> daysOfWeek = [1, 2, 3, 4, 5, 6, 7]; // 1=Mon..7=Sun
  bool active = true;
}
