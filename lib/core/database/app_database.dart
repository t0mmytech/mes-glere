import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../features/logging/domain/daily_log.dart';
import '../../features/dashboard/domain/cycle_record.dart';
import '../../features/onboarding/domain/user_profile.dart';
import '../../features/notifications/domain/medication_reminder.dart';

class AppDatabase {
  static Isar? _instance;

  static Future<Isar> get instance async {
    if (_instance != null && _instance!.isOpen) return _instance!;
    final dir = await getApplicationDocumentsDirectory();
    _instance = await Isar.open(
      [
        CycleRecordSchema,
        DailyLogSchema,
        UserProfileSchema,
        MedicationReminderSchema,
      ],
      directory: dir.path,
      name: 'my_cycle_db',
    );
    return _instance!;
  }

  static Future<void> close() async {
    await _instance?.close();
    _instance = null;
  }
}
