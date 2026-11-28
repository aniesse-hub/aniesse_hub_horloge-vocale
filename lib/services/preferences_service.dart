import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_language.dart';

class PreferencesService {
  static const _languageKey = 'app_language';
  static const _hourlyAnnouncementKey = 'hourly_announcement';

  Future<AppLanguage> loadLanguage() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_languageKey) == AppLanguage.english.name
        ? AppLanguage.english
        : AppLanguage.french;
  }

  Future<bool> loadHourlyAnnouncement() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_hourlyAnnouncementKey) ?? false;
  }

  Future<void> saveLanguage(AppLanguage language) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_languageKey, language.name);
  }

  Future<void> saveHourlyAnnouncement(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_hourlyAnnouncementKey, enabled);
  }
}
