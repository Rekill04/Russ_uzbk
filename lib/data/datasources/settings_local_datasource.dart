import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/app_settings.dart';
import '../../models/custom_collection.dart';

class SettingsLocalDataSource {
  final SharedPreferences _prefs;

  SettingsLocalDataSource(this._prefs);

  AppSettings getSettings() {
    return AppSettings(
      notifications: _prefs.getBool('notifications') ?? true,
      soundEffects: _prefs.getBool('soundEffects') ?? true,
      dailyGoal: _prefs.getInt('dailyGoal') ?? 20,
      language: _migrateLanguage(_prefs.getString('language')),
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    await Future.wait([
      _prefs.setBool('notifications', settings.notifications),
      _prefs.setBool('soundEffects', settings.soundEffects),
      _prefs.setInt('dailyGoal', settings.dailyGoal),
      _prefs.setString('language', settings.language),
    ]);
  }

  String _migrateLanguage(String? stored) {
    switch (stored) {
      case 'Русский': return 'ru';
      case "O'zbekcha": return 'uz';
      case 'English': return 'en';
      default: return stored ?? 'ru';
    }
  }

  Map<String, int> getProgress() {
    final result = <String, int>{};
    for (final key in _prefs.getKeys()) {
      if (key.startsWith('progress_')) {
        result[key.substring(9)] = _prefs.getInt(key) ?? 0;
      }
    }
    return result;
  }

  Future<void> saveProgress(String lessonId, int count) async {
    await _prefs.setInt('progress_$lessonId', count);
  }

  // Per-mode progress: key format is 'mode_{lessonId}_{modeName}'
  Map<String, Set<String>> getModesProgress() {
    final result = <String, Set<String>>{};
    for (final key in _prefs.getKeys()) {
      if (key.startsWith('mode_') && (_prefs.getBool(key) == true)) {
        final rest = key.substring(5);
        final lastUnderscore = rest.lastIndexOf('_');
        if (lastUnderscore > 0) {
          final lessonId = rest.substring(0, lastUnderscore);
          final modeName = rest.substring(lastUnderscore + 1);
          result.putIfAbsent(lessonId, () => {}).add(modeName);
        }
      }
    }
    return result;
  }

  Future<void> saveModeComplete(String lessonId, String modeName) async {
    await _prefs.setBool('mode_${lessonId}_$modeName', true);
  }

  // Per-mode mistake words: key format is 'mistakes_{lessonId}_{modeName}'
  Map<String, Map<String, List<String>>> getMistakesMap() {
    final result = <String, Map<String, List<String>>>{};
    for (final key in _prefs.getKeys()) {
      if (key.startsWith('mistakes_')) {
        final rest = key.substring(9);
        final lastUnderscore = rest.lastIndexOf('_');
        if (lastUnderscore > 0) {
          final lessonId = rest.substring(0, lastUnderscore);
          final modeName = rest.substring(lastUnderscore + 1);
          final jsonStr = _prefs.getString(key);
          if (jsonStr != null) {
            final words = (jsonDecode(jsonStr) as List).cast<String>();
            result.putIfAbsent(lessonId, () => {})[modeName] = words;
          }
        }
      }
    }
    return result;
  }

  Future<void> saveMistakes(
      String lessonId, String modeName, List<String> russians) async {
    await _prefs.setString(
        'mistakes_${lessonId}_$modeName', jsonEncode(russians));
  }

  Future<void> clearMistakes(String lessonId, String modeName) async {
    await _prefs.remove('mistakes_${lessonId}_$modeName');
  }

  List<CustomCollection> getCustomCollections() {
    final s = _prefs.getString('custom_collections');
    if (s == null) return [];
    return CustomCollection.listFromJson(s);
  }

  Future<void> saveCustomCollections(List<CustomCollection> cols) async {
    await _prefs.setString('custom_collections', CustomCollection.listToJson(cols));
  }
}
