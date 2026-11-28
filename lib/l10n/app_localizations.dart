import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uz'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'Русский-Узбек'**
  String get appTitle;

  /// No description provided for @navLessons.
  ///
  /// In ru, this message translates to:
  /// **'Уроки'**
  String get navLessons;

  /// No description provided for @navStatistics.
  ///
  /// In ru, this message translates to:
  /// **'Статистика'**
  String get navStatistics;

  /// No description provided for @navProfile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get navProfile;

  /// No description provided for @lessonsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Уроки'**
  String get lessonsTitle;

  /// No description provided for @lessonProgressLabel.
  ///
  /// In ru, this message translates to:
  /// **'{total} карточек · Изучено: {learned}'**
  String lessonProgressLabel(int total, int learned);

  /// No description provided for @lessonStart.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get lessonStart;

  /// No description provided for @selectMode.
  ///
  /// In ru, this message translates to:
  /// **'Выберите режим'**
  String get selectMode;

  /// No description provided for @wordsInLesson.
  ///
  /// In ru, this message translates to:
  /// **'{count} слов в уроке'**
  String wordsInLesson(int count);

  /// No description provided for @modeViewTitle.
  ///
  /// In ru, this message translates to:
  /// **'Просмотр'**
  String get modeViewTitle;

  /// No description provided for @modeViewSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Знакомство со словами'**
  String get modeViewSubtitle;

  /// No description provided for @modeViewDescription.
  ///
  /// In ru, this message translates to:
  /// **'Ознакомьтесь с новыми словами'**
  String get modeViewDescription;

  /// No description provided for @modeLearnTitle.
  ///
  /// In ru, this message translates to:
  /// **'Изучение'**
  String get modeLearnTitle;

  /// No description provided for @modeLearnSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Флэш-карты'**
  String get modeLearnSubtitle;

  /// No description provided for @modeLearnDescription.
  ///
  /// In ru, this message translates to:
  /// **'Запомните переводы слов'**
  String get modeLearnDescription;

  /// No description provided for @modePracticeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Практика'**
  String get modePracticeTitle;

  /// No description provided for @modePracticeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Письмо на русском'**
  String get modePracticeSubtitle;

  /// No description provided for @modePracticeDescription.
  ///
  /// In ru, this message translates to:
  /// **'Напишите слова на русском'**
  String get modePracticeDescription;

  /// No description provided for @modeTestTitle.
  ///
  /// In ru, this message translates to:
  /// **'Тест'**
  String get modeTestTitle;

  /// No description provided for @modeTestSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Проверка знаний'**
  String get modeTestSubtitle;

  /// No description provided for @modeTestDescription.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте свои знания'**
  String get modeTestDescription;

  /// No description provided for @tapToSeeTranslation.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите, чтобы увидеть перевод'**
  String get tapToSeeTranslation;

  /// No description provided for @showAll.
  ///
  /// In ru, this message translates to:
  /// **'Показать все'**
  String get showAll;

  /// No description provided for @buttonNext.
  ///
  /// In ru, this message translates to:
  /// **'Далее'**
  String get buttonNext;

  /// No description provided for @buttonFinish.
  ///
  /// In ru, this message translates to:
  /// **'Завершить'**
  String get buttonFinish;

  /// No description provided for @buttonCheck.
  ///
  /// In ru, this message translates to:
  /// **'Проверить'**
  String get buttonCheck;

  /// No description provided for @buttonRepeat.
  ///
  /// In ru, this message translates to:
  /// **'Пройти ещё раз'**
  String get buttonRepeat;

  /// No description provided for @buttonAnotherMode.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать другой режим'**
  String get buttonAnotherMode;

  /// No description provided for @buttonBackToLessons.
  ///
  /// In ru, this message translates to:
  /// **'Вернуться к урокам'**
  String get buttonBackToLessons;

  /// No description provided for @buttonContinue.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить'**
  String get buttonContinue;

  /// No description provided for @chooseCorrectTranslation.
  ///
  /// In ru, this message translates to:
  /// **'Выберите правильный перевод'**
  String get chooseCorrectTranslation;

  /// No description provided for @writeTranslationInRussian.
  ///
  /// In ru, this message translates to:
  /// **'Напишите перевод на русском'**
  String get writeTranslationInRussian;

  /// No description provided for @enterTranslationHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите перевод...'**
  String get enterTranslationHint;

  /// No description provided for @exampleLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пример:'**
  String get exampleLabel;

  /// No description provided for @answerCorrect.
  ///
  /// In ru, this message translates to:
  /// **'Верно!'**
  String get answerCorrect;

  /// No description provided for @answerWrong.
  ///
  /// In ru, this message translates to:
  /// **'Правильный ответ: {answer}'**
  String answerWrong(String answer);

  /// No description provided for @sessionComplete.
  ///
  /// In ru, this message translates to:
  /// **'Отлично!'**
  String get sessionComplete;

  /// No description provided for @modeCompleted.
  ///
  /// In ru, this message translates to:
  /// **'Вы завершили режим {mode}'**
  String modeCompleted(String mode);

  /// No description provided for @testTitle.
  ///
  /// In ru, this message translates to:
  /// **'Тест'**
  String get testTitle;

  /// No description provided for @taskCounter.
  ///
  /// In ru, this message translates to:
  /// **'Задание {current} / {total}'**
  String taskCounter(int current, int total);

  /// No description provided for @matchWordsTask.
  ///
  /// In ru, this message translates to:
  /// **'Сопоставьте слова с их переводами'**
  String get matchWordsTask;

  /// No description provided for @selectHint.
  ///
  /// In ru, this message translates to:
  /// **'Выберите...'**
  String get selectHint;

  /// No description provided for @choosePairsTask.
  ///
  /// In ru, this message translates to:
  /// **'Выберите правильные пары'**
  String get choosePairsTask;

  /// No description provided for @typeTranslationTask.
  ///
  /// In ru, this message translates to:
  /// **'Введите перевод'**
  String get typeTranslationTask;

  /// No description provided for @typeTranslationHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите перевод'**
  String get typeTranslationHint;

  /// No description provided for @correctAnswerHint.
  ///
  /// In ru, this message translates to:
  /// **'Правильно: {answer}'**
  String correctAnswerHint(String answer);

  /// No description provided for @testComplete.
  ///
  /// In ru, this message translates to:
  /// **'Тест завершён!'**
  String get testComplete;

  /// No description provided for @testScore.
  ///
  /// In ru, this message translates to:
  /// **'{score} / {total} заданий выполнено верно'**
  String testScore(int score, int total);

  /// No description provided for @statisticsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Статистика'**
  String get statisticsTitle;

  /// No description provided for @wordsLearnedLabel.
  ///
  /// In ru, this message translates to:
  /// **'Изучено слов'**
  String get wordsLearnedLabel;

  /// No description provided for @cardsUnit.
  ///
  /// In ru, this message translates to:
  /// **'карточек'**
  String get cardsUnit;

  /// No description provided for @lessonsCompletedLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пройдено уроков'**
  String get lessonsCompletedLabel;

  /// No description provided for @outOf.
  ///
  /// In ru, this message translates to:
  /// **'из {total}'**
  String outOf(int total);

  /// No description provided for @lessonProgressTitle.
  ///
  /// In ru, this message translates to:
  /// **'Прогресс по урокам'**
  String get lessonProgressTitle;

  /// No description provided for @wordsProgress.
  ///
  /// In ru, this message translates to:
  /// **'{learned} / {total} слов'**
  String wordsProgress(int learned, int total);

  /// No description provided for @settingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settingsTitle;

  /// No description provided for @learningSettingsSection.
  ///
  /// In ru, this message translates to:
  /// **'Настройки обучения'**
  String get learningSettingsSection;

  /// No description provided for @notificationsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get notificationsLabel;

  /// No description provided for @notificationsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания о занятиях'**
  String get notificationsSubtitle;

  /// No description provided for @soundEffectsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Звуковые эффекты'**
  String get soundEffectsLabel;

  /// No description provided for @soundEffectsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Звуки при ответах'**
  String get soundEffectsSubtitle;

  /// No description provided for @dailyGoalLabel.
  ///
  /// In ru, this message translates to:
  /// **'Дневная цель'**
  String get dailyGoalLabel;

  /// No description provided for @cardsPerDayUnit.
  ///
  /// In ru, this message translates to:
  /// **'карточек в день'**
  String get cardsPerDayUnit;

  /// No description provided for @interfaceLanguageSection.
  ///
  /// In ru, this message translates to:
  /// **'Язык интерфейса'**
  String get interfaceLanguageSection;

  /// No description provided for @aboutSection.
  ///
  /// In ru, this message translates to:
  /// **'О приложении'**
  String get aboutSection;

  /// No description provided for @versionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Версия'**
  String get versionLabel;

  /// No description provided for @backToCard.
  ///
  /// In ru, this message translates to:
  /// **'Вернуться к карточке'**
  String get backToCard;

  /// No description provided for @stageCompleted.
  ///
  /// In ru, this message translates to:
  /// **'Этап пройден'**
  String get stageCompleted;

  /// No description provided for @testingRequired.
  ///
  /// In ru, this message translates to:
  /// **'Тестирование'**
  String get testingRequired;

  /// No description provided for @testingRequiredNote.
  ///
  /// In ru, this message translates to:
  /// **'Все режимы пройдены — пройдите тест, чтобы завершить этап'**
  String get testingRequiredNote;

  /// No description provided for @testLockedMessage.
  ///
  /// In ru, this message translates to:
  /// **'Сначала пройдите все режимы'**
  String get testLockedMessage;

  /// No description provided for @retryMistakes.
  ///
  /// In ru, this message translates to:
  /// **'Работа над ошибками'**
  String get retryMistakes;

  /// No description provided for @hasMistakesNote.
  ///
  /// In ru, this message translates to:
  /// **'Были ошибки — при повторе покажут только их'**
  String get hasMistakesNote;

  /// No description provided for @mistakesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Есть ошибки'**
  String get mistakesTitle;

  /// No description provided for @mistakeReviewNote.
  ///
  /// In ru, this message translates to:
  /// **'Пройдите работу над ошибками, чтобы завершить этот режим'**
  String get mistakeReviewNote;

  /// No description provided for @wrongCountNote.
  ///
  /// In ru, this message translates to:
  /// **'Неверно: {wrong} из {total}'**
  String wrongCountNote(int wrong, int total);

  /// No description provided for @lastTimeMistakesTitle.
  ///
  /// In ru, this message translates to:
  /// **'В прошлый раз были ошибки'**
  String get lastTimeMistakesTitle;

  /// No description provided for @lastTimeMistakesSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Вы не смогли перевести эти слова:'**
  String get lastTimeMistakesSubtitle;

  /// No description provided for @mistakesCountBadge.
  ///
  /// In ru, this message translates to:
  /// **'{count} ошибок'**
  String mistakesCountBadge(int count);

  /// No description provided for @startFresh.
  ///
  /// In ru, this message translates to:
  /// **'Начать заново'**
  String get startFresh;

  /// No description provided for @stagesProgressLabel.
  ///
  /// In ru, this message translates to:
  /// **'Режимы: {done} / 3'**
  String stagesProgressLabel(int done);

  /// No description provided for @sectionLabel.
  ///
  /// In ru, this message translates to:
  /// **'Раздел {number}'**
  String sectionLabel(int number);

  /// No description provided for @lessonsCountLabel.
  ///
  /// In ru, this message translates to:
  /// **'{count} уроков'**
  String lessonsCountLabel(int count);

  /// No description provided for @notStartedYet.
  ///
  /// In ru, this message translates to:
  /// **'Ещё не начато'**
  String get notStartedYet;

  /// No description provided for @lessonsCompletedOf.
  ///
  /// In ru, this message translates to:
  /// **'{completed} / {total} уроков пройдено'**
  String lessonsCompletedOf(int completed, int total);

  /// No description provided for @myCollections.
  ///
  /// In ru, this message translates to:
  /// **'Мои подборки'**
  String get myCollections;

  /// No description provided for @wordsCountLabel.
  ///
  /// In ru, this message translates to:
  /// **'{count} слов'**
  String wordsCountLabel(int count);

  /// No description provided for @editLabel.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать'**
  String get editLabel;

  /// No description provided for @deleteLabel.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get deleteLabel;

  /// No description provided for @deleteCollectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить подборку?'**
  String get deleteCollectionTitle;

  /// No description provided for @deleteCollectionConfirm.
  ///
  /// In ru, this message translates to:
  /// **'«{title}» будет удалена безвозвратно.'**
  String deleteCollectionConfirm(String title);

  /// No description provided for @noCollections.
  ///
  /// In ru, this message translates to:
  /// **'Нет подборок'**
  String get noCollections;

  /// No description provided for @noCollectionsHint.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите + чтобы создать свою\nподборку слов'**
  String get noCollectionsHint;

  /// No description provided for @feedbackButton.
  ///
  /// In ru, this message translates to:
  /// **'Обратная связь'**
  String get feedbackButton;

  /// No description provided for @feedbackTitle.
  ///
  /// In ru, this message translates to:
  /// **'Обратная связь'**
  String get feedbackTitle;

  /// No description provided for @feedbackHint.
  ///
  /// In ru, this message translates to:
  /// **'Напишите ваше сообщение...'**
  String get feedbackHint;

  /// No description provided for @feedbackSend.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get feedbackSend;

  /// No description provided for @feedbackSent.
  ///
  /// In ru, this message translates to:
  /// **'Спасибо! Сообщение отправлено.'**
  String get feedbackSent;

  /// No description provided for @feedbackCancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get feedbackCancel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
