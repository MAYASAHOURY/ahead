/// ahead domain contract v0.3: models (PRD §11 ERD), states and repository
/// interfaces. UI code depends only on this library, never on `lib/data/`.
///
/// Owner: Maya (contract); every change is reviewed by Dina
/// (label `contract-change`). See docs/api/README.md.
library;

export 'core/domain_error.dart';
export 'core/result.dart';
export 'core/snapshot.dart';
export 'models/app_notification.dart';
export 'models/app_user.dart';
export 'models/assignment.dart';
export 'models/connection.dart';
export 'models/course.dart';
export 'models/course_page.dart';
export 'models/lecture.dart';
export 'models/lecture_mode.dart';
export 'models/lecture_summary.dart';
export 'models/my_day.dart';
export 'models/practice.dart';
export 'repositories/assignments_repository.dart';
export 'repositories/auth_repository.dart';
export 'repositories/connections_repository.dart';
export 'repositories/courses_repository.dart';
export 'repositories/lecture_mode_repository.dart';
export 'repositories/lectures_repository.dart';
export 'repositories/my_day_repository.dart';
export 'repositories/notifications_repository.dart';
export 'repositories/practice_repository.dart';
export 'repositories/settings_repository.dart';
