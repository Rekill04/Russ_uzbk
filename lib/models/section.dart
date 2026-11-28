import 'lesson.dart';

class Section {
  final String id;
  final String titleRu;
  final String titleUz;
  final List<Lesson> lessons;

  const Section({
    required this.id,
    required this.titleRu,
    required this.titleUz,
    required this.lessons,
  });

  int get completedCount => lessons.where((l) => l.testPassed).length;
  double get progress =>
      lessons.isEmpty ? 0 : completedCount / lessons.length;
}
