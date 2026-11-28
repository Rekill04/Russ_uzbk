class AppSettings {
  final bool notifications;
  final bool soundEffects;
  final int dailyGoal;
  final String language;

  const AppSettings({
    this.notifications = true,
    this.soundEffects = true,
    this.dailyGoal = 20,
    this.language = 'ru',
  });

  AppSettings copyWith({
    bool? notifications,
    bool? soundEffects,
    int? dailyGoal,
    String? language,
  }) {
    return AppSettings(
      notifications: notifications ?? this.notifications,
      soundEffects: soundEffects ?? this.soundEffects,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      language: language ?? this.language,
    );
  }
}
