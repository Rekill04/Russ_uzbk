import 'word.dart';

class Lesson {
  final String id;
  final String title;
  final String subtitle;
  final int totalCards;
  int learnedCards;
  final List<Word> words;
  Set<String> completedModes;

  Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.totalCards,
    required this.learnedCards,
    required this.words,
    Set<String>? completedModes,
  }) : completedModes = completedModes ?? {};

  bool get testPassed => completedModes.contains('test');
  int get completedStageCount =>
      completedModes.where((m) => m != 'test').length;
  bool get allStagesDone => completedStageCount >= 3;
}
