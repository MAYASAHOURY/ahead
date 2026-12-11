import 'package:ahead/domain/core/json.dart';

/// PRD §11 ERD `COURSE` (id, moodleId, name).
final class Course {
  const Course({required this.id, required this.moodleId, required this.name});

  factory Course.fromJson(Json json) => Course(
    id: json['id']! as String,
    moodleId: json['moodleId']! as String,
    name: json['name']! as String,
  );

  final String id;
  final String moodleId;
  final String name;

  Json toJson() => {'id': id, 'moodleId': moodleId, 'name': name};

  @override
  bool operator ==(Object other) =>
      other is Course &&
      other.id == id &&
      other.moodleId == moodleId &&
      other.name == name;

  @override
  int get hashCode => Object.hash(id, moodleId, name);

  @override
  String toString() => 'Course($id, $name)';
}

/// PRD §11 ERD `ENROLLMENT` (userId, courseId). Written only by the server
/// after verifying the course through the student's own Moodle connection.
final class Enrollment {
  const Enrollment({required this.userId, required this.courseId});

  factory Enrollment.fromJson(Json json) => Enrollment(
    userId: json['userId']! as String,
    courseId: json['courseId']! as String,
  );

  final String userId;
  final String courseId;

  Json toJson() => {'userId': userId, 'courseId': courseId};

  @override
  bool operator ==(Object other) =>
      other is Enrollment &&
      other.userId == userId &&
      other.courseId == courseId;

  @override
  int get hashCode => Object.hash(userId, courseId);
}
