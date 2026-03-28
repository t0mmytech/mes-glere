import 'package:isar/isar.dart';

part 'daily_log.g.dart';

@collection
class DailyLog {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late DateTime date;

  /// Flow intensity: 0=none, 1=spotting, 2=light, 3=medium, 4=heavy
  int flowIntensity = 0;

  /// Mood score: 1=terrible, 2=bad, 3=okay, 4=good, 5=great
  int? moodScore;

  List<String> moodTags = [];

  List<String> symptoms = [];

  /// Basal body temperature in Celsius
  double? basalTemperature;

  /// Energy level: 1-5
  int? energyLevel;

  bool intimacy = false;
  bool protectedIntimacy = false;

  /// Cervical mucus: dry, sticky, creamy, watery, eggWhite
  String? cervicalMucus;

  String? notes;

  int? cycleRecordId;
}

enum FlowIntensity {
  none,
  spotting,
  light,
  medium,
  heavy;

  String get label {
    switch (this) {
      case FlowIntensity.none:
        return 'none';
      case FlowIntensity.spotting:
        return 'spotting';
      case FlowIntensity.light:
        return 'light';
      case FlowIntensity.medium:
        return 'medium';
      case FlowIntensity.heavy:
        return 'heavy';
    }
  }
}

enum MoodScore {
  terrible(1),
  bad(2),
  okay(3),
  good(4),
  great(5);

  const MoodScore(this.value);
  final int value;
}

enum CervicalMucus {
  dry,
  sticky,
  creamy,
  watery,
  eggWhite,
}

enum CyclePhase {
  menstrual,
  follicular,
  ovulation,
  luteal,
}
