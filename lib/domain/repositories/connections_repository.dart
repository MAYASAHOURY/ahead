import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/connection.dart';

/// Connecting and disconnecting Moodle and the calendar (FR-2, FR-3, US-1).
///
/// **Security contract:**
/// * The Moodle token is a personal Web Services token pasted by the student.
///   It is handed to the backend once in [connectMoodle], validated and stored
///   **encrypted server-side only**. It is never returned, cached, logged or
///   put in a URL by any implementation.
/// * A Moodle password is never requested, and Moodle's password-based token
///   endpoint is never called (enforced by the Semgrep rule
///   `ahead-moodle-password-login`).
/// * All access is read-only.
abstract interface class ConnectionsRepository {
  /// Current connections of the signed-in user (status + last sync only).
  Stream<Snapshot<List<Connection>>> watchConnections();

  /// Validates [token] and returns the student's current-semester courses
  /// (US-1: within 30 s).
  ///
  /// * `Ok([])`: valid token but no active courses (US-1 edge: "לא נמצאו
  ///   קורסים פעילים").
  /// * `Err(invalidMoodleToken)`: wrong or expired token; **nothing is
  ///   saved** (US-1 error).
  /// * `Err(network)` / `Err(serviceUnavailable)`: try again later.
  Future<Result<List<MoodleCourseOption>>> connectMoodle(String token);

  /// Imports the courses the student selected after [connectMoodle].
  /// Errors: invalidMoodleToken (token no longer valid), network.
  Future<Result<void>> importCourses(List<String> moodleCourseIds);

  /// Connects the calendar with read-only access (Google `calendar.readonly`).
  /// Errors: cancelled, network.
  Future<Result<void>> connectCalendar();

  /// Disconnects [type]: revokes the token where possible and deletes that
  /// system's data (FR-3, FR-17).
  Future<Result<void>> disconnect(ConnectionType type);
}
