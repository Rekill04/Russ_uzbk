import '../../models/lesson.dart';
import '../../domain/repositories/lesson_repository.dart';
import '../lessons_data.dart';

class LessonRepositoryImpl implements LessonRepository {
  @override
  List<Lesson> getLessons() => lessons;
}
