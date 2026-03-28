import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../../core/database/app_database.dart';
import '../../onboarding/domain/user_profile.dart';

class LocaleNotifier extends StateNotifier<String> {
  LocaleNotifier() : super('fr');

  Future<void> loadLocale() async {
    final isar = await AppDatabase.instance;
    final profile = await isar.userProfiles.get(0);
    if (profile != null) {
      state = profile.locale;
    }
  }

  Future<void> setLocale(String locale) async {
    state = locale;
    final isar = await AppDatabase.instance;
    final profile = await isar.userProfiles.get(0);
    if (profile != null) {
      profile.locale = locale;
      await isar.writeTxn(() async {
        await isar.userProfiles.put(profile);
      });
    }
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, String>(
  (ref) => LocaleNotifier(),
);
