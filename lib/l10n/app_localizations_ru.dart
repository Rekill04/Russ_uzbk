// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Русский-Узбек';

  @override
  String get navLessons => 'Уроки';

  @override
  String get navStatistics => 'Статистика';

  @override
  String get navProfile => 'Профиль';

  @override
  String get lessonsTitle => 'Уроки';

  @override
  String lessonProgressLabel(int total, int learned) {
    return '$total карточек · Изучено: $learned';
  }

  @override
  String get lessonStart => 'Начать';

  @override
  String get selectMode => 'Выберите режим';

  @override
  String wordsInLesson(int count) {
    return '$count слов в уроке';
  }

  @override
  String get modeViewTitle => 'Просмотр';

  @override
  String get modeViewSubtitle => 'Знакомство со словами';

  @override
  String get modeViewDescription => 'Ознакомьтесь с новыми словами';

  @override
  String get modeLearnTitle => 'Изучение';

  @override
  String get modeLearnSubtitle => 'Флэш-карты';

  @override
  String get modeLearnDescription => 'Запомните переводы слов';

  @override
  String get modePracticeTitle => 'Практика';

  @override
  String get modePracticeSubtitle => 'Письмо на русском';

  @override
  String get modePracticeDescription => 'Напишите слова на русском';

  @override
  String get modeTestTitle => 'Тест';

  @override
  String get modeTestSubtitle => 'Проверка знаний';

  @override
  String get modeTestDescription => 'Проверьте свои знания';

  @override
  String get tapToSeeTranslation => 'Нажмите, чтобы увидеть перевод';

  @override
  String get showAll => 'Показать все';

  @override
  String get buttonNext => 'Далее';

  @override
  String get buttonFinish => 'Завершить';

  @override
  String get buttonCheck => 'Проверить';

  @override
  String get buttonRepeat => 'Пройти ещё раз';

  @override
  String get buttonAnotherMode => 'Выбрать другой режим';

  @override
  String get buttonBackToLessons => 'Вернуться к урокам';

  @override
  String get buttonContinue => 'Продолжить';

  @override
  String get chooseCorrectTranslation => 'Выберите правильный перевод';

  @override
  String get writeTranslationInRussian => 'Напишите перевод на русском';

  @override
  String get enterTranslationHint => 'Введите перевод...';

  @override
  String get exampleLabel => 'Пример:';

  @override
  String get answerCorrect => 'Верно!';

  @override
  String answerWrong(String answer) {
    return 'Правильный ответ: $answer';
  }

  @override
  String get sessionComplete => 'Отлично!';

  @override
  String modeCompleted(String mode) {
    return 'Вы завершили режим $mode';
  }

  @override
  String get testTitle => 'Тест';

  @override
  String taskCounter(int current, int total) {
    return 'Задание $current / $total';
  }

  @override
  String get matchWordsTask => 'Сопоставьте слова с их переводами';

  @override
  String get selectHint => 'Выберите...';

  @override
  String get choosePairsTask => 'Выберите правильные пары';

  @override
  String get typeTranslationTask => 'Введите перевод';

  @override
  String get typeTranslationHint => 'Введите перевод';

  @override
  String correctAnswerHint(String answer) {
    return 'Правильно: $answer';
  }

  @override
  String get testComplete => 'Тест завершён!';

  @override
  String testScore(int score, int total) {
    return '$score / $total заданий выполнено верно';
  }

  @override
  String get statisticsTitle => 'Статистика';

  @override
  String get wordsLearnedLabel => 'Изучено слов';

  @override
  String get cardsUnit => 'карточек';

  @override
  String get lessonsCompletedLabel => 'Пройдено уроков';

  @override
  String outOf(int total) {
    return 'из $total';
  }

  @override
  String get lessonProgressTitle => 'Прогресс по урокам';

  @override
  String wordsProgress(int learned, int total) {
    return '$learned / $total слов';
  }

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get learningSettingsSection => 'Настройки обучения';

  @override
  String get notificationsLabel => 'Уведомления';

  @override
  String get notificationsSubtitle => 'Напоминания о занятиях';

  @override
  String get soundEffectsLabel => 'Звуковые эффекты';

  @override
  String get soundEffectsSubtitle => 'Звуки при ответах';

  @override
  String get dailyGoalLabel => 'Дневная цель';

  @override
  String get cardsPerDayUnit => 'карточек в день';

  @override
  String get interfaceLanguageSection => 'Язык интерфейса';

  @override
  String get aboutSection => 'О приложении';

  @override
  String get versionLabel => 'Версия';

  @override
  String get backToCard => 'Вернуться к карточке';

  @override
  String get stageCompleted => 'Этап пройден';

  @override
  String get testingRequired => 'Тестирование';

  @override
  String get testingRequiredNote =>
      'Все режимы пройдены — пройдите тест, чтобы завершить этап';

  @override
  String get testLockedMessage => 'Сначала пройдите все режимы';

  @override
  String get retryMistakes => 'Работа над ошибками';

  @override
  String get hasMistakesNote => 'Были ошибки — при повторе покажут только их';

  @override
  String get mistakesTitle => 'Есть ошибки';

  @override
  String get mistakeReviewNote =>
      'Пройдите работу над ошибками, чтобы завершить этот режим';

  @override
  String wrongCountNote(int wrong, int total) {
    return 'Неверно: $wrong из $total';
  }

  @override
  String get lastTimeMistakesTitle => 'В прошлый раз были ошибки';

  @override
  String get lastTimeMistakesSubtitle => 'Вы не смогли перевести эти слова:';

  @override
  String mistakesCountBadge(int count) {
    return '$count ошибок';
  }

  @override
  String get startFresh => 'Начать заново';

  @override
  String stagesProgressLabel(int done) {
    return 'Режимы: $done / 3';
  }

  @override
  String sectionLabel(int number) {
    return 'Раздел $number';
  }

  @override
  String lessonsCountLabel(int count) {
    return '$count уроков';
  }

  @override
  String get notStartedYet => 'Ещё не начато';

  @override
  String lessonsCompletedOf(int completed, int total) {
    return '$completed / $total уроков пройдено';
  }

  @override
  String get myCollections => 'Мои подборки';

  @override
  String wordsCountLabel(int count) {
    return '$count слов';
  }

  @override
  String get editLabel => 'Редактировать';

  @override
  String get deleteLabel => 'Удалить';

  @override
  String get deleteCollectionTitle => 'Удалить подборку?';

  @override
  String deleteCollectionConfirm(String title) {
    return '«$title» будет удалена безвозвратно.';
  }

  @override
  String get noCollections => 'Нет подборок';

  @override
  String get noCollectionsHint => 'Нажмите + чтобы создать свою\nподборку слов';

  @override
  String get feedbackButton => 'Обратная связь';

  @override
  String get feedbackTitle => 'Обратная связь';

  @override
  String get feedbackHint => 'Напишите ваше сообщение...';

  @override
  String get feedbackSend => 'Отправить';

  @override
  String get feedbackSent => 'Спасибо! Сообщение отправлено.';

  @override
  String get feedbackCancel => 'Отмена';
}
