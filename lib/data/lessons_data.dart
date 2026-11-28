import '../models/lesson.dart';
import 'sections_data.dart';

final List<Lesson> lessons =
    allSections.expand((s) => s.lessons).toList();
