import 'package:isar/isar.dart';

part 'user_profile.g.dart';

@collection
class UserProfile {
  Id id = 0; // Singleton - always ID 0

  int usualCycleLength = 28;
  int usualPeriodLength = 5;
  DateTime? lastPeriodStart;

  /// Goal: 'tracking', 'conception', 'contraception'
  String goal = 'tracking';

  // Notification preferences
  bool notifyPeriodReminder = true;
  int periodReminderDaysBefore = 2;
  bool notifyDailyLog = true;
  String dailyLogTime = '20:00';
  bool notifyPill = false;
  String pillTime = '08:00';
  bool notifyFertility = false;

  // App settings
  String locale = 'fr';
  bool onboardingComplete = false;
  bool biometricEnabled = false;

  // Subscription
  bool isSubscribed = false;
  DateTime? subscriptionExpiry;
}

enum UserGoal {
  tracking,
  conception,
  contraception;

  String get label {
    switch (this) {
      case UserGoal.tracking:
        return 'tracking';
      case UserGoal.conception:
        return 'conception';
      case UserGoal.contraception:
        return 'contraception';
    }
  }
}
