// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appTitle => 'Rus-O\'zbek';

  @override
  String get navLessons => 'Darslar';

  @override
  String get navStatistics => 'Statistika';

  @override
  String get navProfile => 'Profil';

  @override
  String get lessonsTitle => 'Darslar';

  @override
  String lessonProgressLabel(int total, int learned) {
    return '$total ta kartochka · O\'rganildi: $learned';
  }

  @override
  String get lessonStart => 'Boshlash';

  @override
  String get selectMode => 'Rejimni tanlang';

  @override
  String wordsInLesson(int count) {
    return 'Darsda $count ta so\'z';
  }

  @override
  String get modeViewTitle => 'Ko\'rish';

  @override
  String get modeViewSubtitle => 'So\'zlarni ko\'rish';

  @override
  String get modeViewDescription => 'Yangi so\'zlar bilan tanishing';

  @override
  String get modeLearnTitle => 'O\'rganish';

  @override
  String get modeLearnSubtitle => 'O\'rganish';

  @override
  String get modeLearnDescription => 'So\'z tarjimalarini yodlang';

  @override
  String get modePracticeTitle => 'Mashq';

  @override
  String get modePracticeSubtitle => 'Mashq';

  @override
  String get modePracticeDescription => 'So\'zlarni ruscha yozing';

  @override
  String get modeTestTitle => 'Test';

  @override
  String get modeTestSubtitle => 'Test';

  @override
  String get modeTestDescription => 'Bilimingizni sinab ko\'ring';

  @override
  String get tapToSeeTranslation => 'Tarjimani ko\'rish uchun bosing';

  @override
  String get showAll => 'Hammasini ko\'rsatish';

  @override
  String get buttonNext => 'Keyingi';

  @override
  String get buttonFinish => 'Tugatish';

  @override
  String get buttonCheck => 'Tekshirish';

  @override
  String get buttonRepeat => 'Qayta o\'tish';

  @override
  String get buttonAnotherMode => 'Boshqa rejimni tanlash';

  @override
  String get buttonBackToLessons => 'Darslarga qaytish';

  @override
  String get buttonContinue => 'Davom etish';

  @override
  String get chooseCorrectTranslation => 'To\'g\'ri tarjimani tanlang';

  @override
  String get writeTranslationInRussian => 'Ruscha tarjimani yozing';

  @override
  String get enterTranslationHint => 'Tarjimani kiriting...';

  @override
  String get exampleLabel => 'Misol:';

  @override
  String get answerCorrect => 'To\'g\'ri!';

  @override
  String answerWrong(String answer) {
    return 'To\'g\'ri javob: $answer';
  }

  @override
  String get sessionComplete => 'Ajoyib!';

  @override
  String modeCompleted(String mode) {
    return '$mode rejimi yakunlandi';
  }

  @override
  String get testTitle => 'Test';

  @override
  String taskCounter(int current, int total) {
    return '$current / $total topshiriq';
  }

  @override
  String get matchWordsTask => 'So\'zlarni tarjimasiga moslang';

  @override
  String get selectHint => 'Tanlang...';

  @override
  String get choosePairsTask => 'To\'g\'ri juftliklarni tanlang';

  @override
  String get typeTranslationTask => 'Tarjimani kiriting';

  @override
  String get typeTranslationHint => 'Tarjimani kiriting';

  @override
  String correctAnswerHint(String answer) {
    return 'To\'g\'ri: $answer';
  }

  @override
  String get testComplete => 'Test yakunlandi!';

  @override
  String testScore(int score, int total) {
    return '$score / $total ta topshiriq to\'g\'ri';
  }

  @override
  String get statisticsTitle => 'Statistika';

  @override
  String get wordsLearnedLabel => 'O\'rganilgan so\'zlar';

  @override
  String get cardsUnit => 'kartochka';

  @override
  String get lessonsCompletedLabel => 'O\'tilgan darslar';

  @override
  String outOf(int total) {
    return '$total dan';
  }

  @override
  String get lessonProgressTitle => 'Darslar bo\'yicha progress';

  @override
  String wordsProgress(int learned, int total) {
    return '$learned / $total so\'z';
  }

  @override
  String get settingsTitle => 'Sozlamalar';

  @override
  String get learningSettingsSection => 'O\'qish sozlamalari';

  @override
  String get notificationsLabel => 'Bildirishnomalar';

  @override
  String get notificationsSubtitle => 'Dars eslatmalari';

  @override
  String get soundEffectsLabel => 'Ovoz effektlari';

  @override
  String get soundEffectsSubtitle => 'Javoblarda ovoz';

  @override
  String get dailyGoalLabel => 'Kunlik maqsad';

  @override
  String get cardsPerDayUnit => 'kuniga kartochka';

  @override
  String get interfaceLanguageSection => 'Interfeys tili';

  @override
  String get aboutSection => 'Ilova haqida';

  @override
  String get versionLabel => 'Versiya';

  @override
  String get backToCard => 'Kartaga qaytish';

  @override
  String get stageCompleted => 'Bosqich yakunlandi';

  @override
  String get testingRequired => 'Test topshiriq';

  @override
  String get testingRequiredNote =>
      'Barcha rejimlar o\'tildi — bosqichni yakunlash uchun testni o\'ting';

  @override
  String get testLockedMessage => 'Avval barcha rejimlarni o\'ting';

  @override
  String get retryMistakes => 'Xatolar ustida ishlash';

  @override
  String get hasMistakesNote =>
      'Xatolar bor edi — takrorlashda faqat ular ko\'rsatiladi';

  @override
  String get mistakesTitle => 'Xatolar bor';

  @override
  String get mistakeReviewNote =>
      'Bu rejimni yakunlash uchun xatolar ustida ishlang';

  @override
  String wrongCountNote(int wrong, int total) {
    return 'Noto\'g\'ri: $wrong / $total';
  }

  @override
  String get lastTimeMistakesTitle => 'O\'tgan safar xatolar bor edi';

  @override
  String get lastTimeMistakesSubtitle =>
      'Bu so\'zlarni tarjima qila olmadingiz:';

  @override
  String mistakesCountBadge(int count) {
    return 'O\'tgan safardan $count xato';
  }

  @override
  String get startFresh => 'Yangidan boshlash';

  @override
  String stagesProgressLabel(int done) {
    return 'Bosqichlar: $done / 3';
  }

  @override
  String sectionLabel(int number) {
    return 'Bo\'lim $number';
  }

  @override
  String lessonsCountLabel(int count) {
    return '$count ta dars';
  }

  @override
  String get notStartedYet => 'Hali boshlanmagan';

  @override
  String lessonsCompletedOf(int completed, int total) {
    return '$completed / $total dars o\'tildi';
  }

  @override
  String get myCollections => 'Mening to\'plamlarim';

  @override
  String wordsCountLabel(int count) {
    return '$count ta so\'z';
  }

  @override
  String get editLabel => 'Tahrirlash';

  @override
  String get deleteLabel => 'O\'chirish';

  @override
  String get deleteCollectionTitle => 'To\'plamni o\'chirish?';

  @override
  String deleteCollectionConfirm(String title) {
    return '«$title» butunlay o\'chiriladi.';
  }

  @override
  String get noCollections => 'To\'plamlar yo\'q';

  @override
  String get noCollectionsHint =>
      '+ tugmasini bosib\nso\'zlar to\'plamini yarating';

  @override
  String get feedbackButton => 'Fikr-mulohaza';

  @override
  String get feedbackTitle => 'Fikr-mulohaza';

  @override
  String get feedbackHint => 'Xabaringizni yozing...';

  @override
  String get feedbackSend => 'Yuborish';

  @override
  String get feedbackSent => 'Rahmat! Xabar yuborildi.';

  @override
  String get feedbackCancel => 'Bekor qilish';
}
