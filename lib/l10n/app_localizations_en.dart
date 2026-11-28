// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Russian-Uzbek';

  @override
  String get navLessons => 'Lessons';

  @override
  String get navStatistics => 'Statistics';

  @override
  String get navProfile => 'Profile';

  @override
  String get lessonsTitle => 'Lessons';

  @override
  String lessonProgressLabel(int total, int learned) {
    return '$total cards · Learned: $learned';
  }

  @override
  String get lessonStart => 'Start';

  @override
  String get selectMode => 'Select mode';

  @override
  String wordsInLesson(int count) {
    return '$count words in lesson';
  }

  @override
  String get modeViewTitle => 'View';

  @override
  String get modeViewSubtitle => 'Browse words';

  @override
  String get modeViewDescription => 'Get acquainted with new words';

  @override
  String get modeLearnTitle => 'Learn';

  @override
  String get modeLearnSubtitle => 'Study';

  @override
  String get modeLearnDescription => 'Memorize word translations';

  @override
  String get modePracticeTitle => 'Practice';

  @override
  String get modePracticeSubtitle => 'Practice';

  @override
  String get modePracticeDescription => 'Write words in Russian';

  @override
  String get modeTestTitle => 'Test';

  @override
  String get modeTestSubtitle => 'Test';

  @override
  String get modeTestDescription => 'Test your knowledge';

  @override
  String get tapToSeeTranslation => 'Tap to see translation';

  @override
  String get showAll => 'Show all';

  @override
  String get buttonNext => 'Next';

  @override
  String get buttonFinish => 'Finish';

  @override
  String get buttonCheck => 'Check';

  @override
  String get buttonRepeat => 'Repeat';

  @override
  String get buttonAnotherMode => 'Choose another mode';

  @override
  String get buttonBackToLessons => 'Back to lessons';

  @override
  String get buttonContinue => 'Continue';

  @override
  String get chooseCorrectTranslation => 'Choose the correct translation';

  @override
  String get writeTranslationInRussian => 'Write the translation in Russian';

  @override
  String get enterTranslationHint => 'Enter translation...';

  @override
  String get exampleLabel => 'Example:';

  @override
  String get answerCorrect => 'Correct!';

  @override
  String answerWrong(String answer) {
    return 'Correct answer: $answer';
  }

  @override
  String get sessionComplete => 'Excellent!';

  @override
  String modeCompleted(String mode) {
    return 'You completed $mode mode';
  }

  @override
  String get testTitle => 'Test';

  @override
  String taskCounter(int current, int total) {
    return 'Task $current / $total';
  }

  @override
  String get matchWordsTask => 'Match words to their translations';

  @override
  String get selectHint => 'Select...';

  @override
  String get choosePairsTask => 'Choose the correct pairs';

  @override
  String get typeTranslationTask => 'Enter translation';

  @override
  String get typeTranslationHint => 'Enter translation';

  @override
  String correctAnswerHint(String answer) {
    return 'Correct: $answer';
  }

  @override
  String get testComplete => 'Test completed!';

  @override
  String testScore(int score, int total) {
    return '$score / $total tasks correct';
  }

  @override
  String get statisticsTitle => 'Statistics';

  @override
  String get wordsLearnedLabel => 'Words learned';

  @override
  String get cardsUnit => 'cards';

  @override
  String get lessonsCompletedLabel => 'Lessons completed';

  @override
  String outOf(int total) {
    return 'of $total';
  }

  @override
  String get lessonProgressTitle => 'Lesson progress';

  @override
  String wordsProgress(int learned, int total) {
    return '$learned / $total words';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get learningSettingsSection => 'Learning settings';

  @override
  String get notificationsLabel => 'Notifications';

  @override
  String get notificationsSubtitle => 'Study reminders';

  @override
  String get soundEffectsLabel => 'Sound effects';

  @override
  String get soundEffectsSubtitle => 'Sounds on answers';

  @override
  String get dailyGoalLabel => 'Daily goal';

  @override
  String get cardsPerDayUnit => 'cards per day';

  @override
  String get interfaceLanguageSection => 'Interface language';

  @override
  String get aboutSection => 'About';

  @override
  String get versionLabel => 'Version';

  @override
  String get backToCard => 'Back to card';

  @override
  String get stageCompleted => 'Stage complete';

  @override
  String get testingRequired => 'Testing';

  @override
  String get testingRequiredNote =>
      'All modes done — take the test to complete this stage';

  @override
  String get testLockedMessage => 'Complete all modes first';

  @override
  String get retryMistakes => 'Work on mistakes';

  @override
  String get hasMistakesNote => 'You had mistakes — retry will show only those';

  @override
  String get mistakesTitle => 'Mistakes found';

  @override
  String get mistakeReviewNote =>
      'Complete work on mistakes to finish this mode';

  @override
  String wrongCountNote(int wrong, int total) {
    return 'Wrong: $wrong of $total';
  }

  @override
  String get lastTimeMistakesTitle => 'Mistakes from last time';

  @override
  String get lastTimeMistakesSubtitle => 'You couldn\'t translate these words:';

  @override
  String mistakesCountBadge(int count) {
    return '$count mistakes';
  }

  @override
  String get startFresh => 'Start over';

  @override
  String stagesProgressLabel(int done) {
    return 'Modes: $done / 3';
  }

  @override
  String sectionLabel(int number) {
    return 'Section $number';
  }

  @override
  String lessonsCountLabel(int count) {
    return '$count lessons';
  }

  @override
  String get notStartedYet => 'Not started yet';

  @override
  String lessonsCompletedOf(int completed, int total) {
    return '$completed / $total lessons done';
  }

  @override
  String get myCollections => 'My collections';

  @override
  String wordsCountLabel(int count) {
    return '$count words';
  }

  @override
  String get editLabel => 'Edit';

  @override
  String get deleteLabel => 'Delete';

  @override
  String get deleteCollectionTitle => 'Delete collection?';

  @override
  String deleteCollectionConfirm(String title) {
    return '«$title» will be deleted permanently.';
  }

  @override
  String get noCollections => 'No collections';

  @override
  String get noCollectionsHint => 'Tap + to create your\nword collection';

  @override
  String get feedbackButton => 'Feedback';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackHint => 'Write your message...';

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackSent => 'Thank you! Message sent.';

  @override
  String get feedbackCancel => 'Cancel';
}
