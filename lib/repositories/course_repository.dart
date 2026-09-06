import '../models/course.dart';
import '../models/enums.dart';
import '../services/education/local_education_engine.dart';

/// Abstraction over the source of courses for a dream's category.
///
/// The UI communicates with this interface rather than hardcoded lists, so a
/// backend / course provider API can replace the local sample data later
/// without touching screens.
abstract class CourseRepository {
  /// Courses relevant to the given dream [category].
  Future<List<Course>> getCourses(DreamCategory? category);
}

/// Local implementation backed by the development dataset exposed through the
/// [LocalEducationEngine]. Replaceable by a remote repository later.
class LocalCourseRepository implements CourseRepository {
  LocalCourseRepository(this._engine);

  final LocalEducationEngine _engine;

  @override
  Future<List<Course>> getCourses(DreamCategory? category) async {
    return _engine.coursesFor(category);
  }
}
