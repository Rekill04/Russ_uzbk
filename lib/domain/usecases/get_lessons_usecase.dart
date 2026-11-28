import '../../models/lesson.dart';
import '../repositories/lesson_repository.dart';

class GetLessonsUseCase {
  final LessonRepository _repository;

  GetLessonsUseCase(this._repository);

  List<Lesson> call() => _repository.getLessons();
}
