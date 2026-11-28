import '../../models/lesson.dart';

abstract class LessonRepository {
  List<Lesson> getLessons();
}
