import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/services/notification_service.dart';
import '../../core/services/tts_service.dart';
import '../../data/datasources/settings_local_datasource.dart';
import '../../data/repositories/lesson_repository_impl.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/lesson_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/usecases/get_lessons_usecase.dart';
import '../../domain/usecases/get_settings_usecase.dart';
import '../../domain/usecases/save_settings_usecase.dart';
import '../../data/sections_data.dart';
import '../../models/custom_collection.dart';
import '../../models/lesson.dart';
import '../../models/section.dart';

// ── TTS ───────────────────────────────────────────────────────────────────────

final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService();
  ref.onDispose(service.dispose);
  return service;
});

// ── Infrastructure ────────────────────────────────────────────────────────────

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override in ProviderScope');
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  throw UnimplementedError('Override in ProviderScope');
});

// ── Data layer ────────────────────────────────────────────────────────────────

final settingsDataSourceProvider = Provider<SettingsLocalDataSource>((ref) {
  return SettingsLocalDataSource(ref.read(sharedPreferencesProvider));
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl(ref.read(settingsDataSourceProvider));
});

final lessonRepositoryProvider = Provider<LessonRepository>((ref) {
  return LessonRepositoryImpl();
});

// ── Use cases ─────────────────────────────────────────────────────────────────

final getSettingsUseCaseProvider = Provider<GetSettingsUseCase>((ref) {
  return GetSettingsUseCase(ref.read(settingsRepositoryProvider));
});

final saveSettingsUseCaseProvider = Provider<SaveSettingsUseCase>((ref) {
  return SaveSettingsUseCase(ref.read(settingsRepositoryProvider));
});

final getLessonsUseCaseProvider = Provider<GetLessonsUseCase>((ref) {
  return GetLessonsUseCase(ref.read(lessonRepositoryProvider));
});

// ── Lesson progress ───────────────────────────────────────────────────────────

class LessonProgressNotifier extends Notifier<Map<String, Set<String>>> {
  @override
  Map<String, Set<String>> build() {
    return ref.read(settingsDataSourceProvider).getModesProgress();
  }

  Future<void> markModeComplete(String lessonId, String modeName) async {
    final updated = <String, Set<String>>{
      for (final e in state.entries) e.key: Set.from(e.value),
    };
    updated.putIfAbsent(lessonId, () => {}).add(modeName);
    state = updated;
    await ref
        .read(settingsDataSourceProvider)
        .saveModeComplete(lessonId, modeName);
  }

  bool isModeDone(String lessonId, String modeName) =>
      state[lessonId]?.contains(modeName) ?? false;

  bool isStageComplete(String lessonId) {
    final done = state[lessonId] ?? {};
    return {'view', 'learn', 'practice'}.every(done.contains);
  }

  bool isTestPassed(String lessonId) =>
      state[lessonId]?.contains('test') ?? false;
}

final lessonProgressProvider =
    NotifierProvider<LessonProgressNotifier, Map<String, Set<String>>>(
      LessonProgressNotifier.new,
    );

// ── Lesson mistakes ───────────────────────────────────────────────────────────

class LessonMistakesNotifier
    extends Notifier<Map<String, Map<String, List<String>>>> {
  @override
  Map<String, Map<String, List<String>>> build() =>
      ref.read(settingsDataSourceProvider).getMistakesMap();

  Future<void> saveMistakes(
      String lessonId, String modeName, List<String> russians) async {
    final updated = {
      for (final e in state.entries)
        e.key: Map<String, List<String>>.from(e.value),
    };
    updated.putIfAbsent(lessonId, () => {})[modeName] = russians;
    state = updated;
    await ref
        .read(settingsDataSourceProvider)
        .saveMistakes(lessonId, modeName, russians);
  }

  Future<void> clearMistakes(String lessonId, String modeName) async {
    final updated = {
      for (final e in state.entries)
        e.key: Map<String, List<String>>.from(e.value),
    };
    updated[lessonId]?.remove(modeName);
    state = updated;
    await ref
        .read(settingsDataSourceProvider)
        .clearMistakes(lessonId, modeName);
  }

  List<String> getFor(String lessonId, String modeName) =>
      state[lessonId]?[modeName] ?? [];
}

final lessonMistakesProvider = NotifierProvider<LessonMistakesNotifier,
    Map<String, Map<String, List<String>>>>(LessonMistakesNotifier.new);

// ── Lessons ───────────────────────────────────────────────────────────────────

final lessonsProvider = Provider<List<Lesson>>((ref) {
  final lessons = ref.read(getLessonsUseCaseProvider).call();
  final progress = ref.watch(lessonProgressProvider);
  for (final lesson in lessons) {
    lesson.completedModes = Set.from(progress[lesson.id] ?? {});
  }
  return lessons;
});

// ── Settings notifier ─────────────────────────────────────────────────────────

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    return ref.read(getSettingsUseCaseProvider).call();
  }

  Future<void> _save(AppSettings updated) async {
    state = updated;
    await ref.read(saveSettingsUseCaseProvider).call(updated);
  }

  Future<void> setNotifications(bool value) async {
    await _save(state.copyWith(notifications: value));
    final svc = ref.read(notificationServiceProvider);
    if (value) {
      await svc.scheduleDailyReminder(state.dailyGoal);
    } else {
      await svc.cancelAll();
    }
  }

  Future<void> setSoundEffects(bool value) async {
    await _save(state.copyWith(soundEffects: value));
  }

  Future<void> setDailyGoal(int value) async {
    await _save(state.copyWith(dailyGoal: value));
    if (state.notifications) {
      await ref.read(notificationServiceProvider).scheduleDailyReminder(value);
    }
  }

  Future<void> setLanguage(String value) async {
    await _save(state.copyWith(language: value));
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

// ── Custom collections ────────────────────────────────────────────────────────

class CustomCollectionsNotifier extends Notifier<List<CustomCollection>> {
  @override
  List<CustomCollection> build() =>
      ref.read(settingsDataSourceProvider).getCustomCollections();

  Future<void> add(CustomCollection c) async {
    state = [...state, c];
    await ref.read(settingsDataSourceProvider).saveCustomCollections(state);
  }

  Future<void> update(CustomCollection c) async {
    state = [for (final e in state) e.id == c.id ? c : e];
    await ref.read(settingsDataSourceProvider).saveCustomCollections(state);
  }

  Future<void> delete(String id) async {
    state = state.where((e) => e.id != id).toList();
    await ref.read(settingsDataSourceProvider).saveCustomCollections(state);
  }
}

// ── Sections ──────────────────────────────────────────────────────────────────

final sectionsProvider = Provider<List<Section>>((ref) {
  final progress = ref.watch(lessonProgressProvider);
  for (final section in allSections) {
    for (final lesson in section.lessons) {
      lesson.completedModes = Set.from(progress[lesson.id] ?? {});
    }
  }
  return allSections;
});

// ─────────────────────────────────────────────────────────────────────────────

final customCollectionsProvider =
    NotifierProvider<CustomCollectionsNotifier, List<CustomCollection>>(
      CustomCollectionsNotifier.new,
    );
