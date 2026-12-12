import 'package:ahead/domain/core/json.dart';

/// PRD §11 ERD `ASSIGNMENT` (id, courseId, title, dueAt).
final class Assignment {
  const Assignment({
    required this.id,
    required this.courseId,
    required this.title,
    required this.dueAt,
  });

  factory Assignment.fromJson(Json json) => Assignment(
    id: json['id']! as String,
    courseId: json['courseId']! as String,
    title: json['title']! as String,
    dueAt: dateFromJson(json['dueAt']),
  );

  final String id;
  final String courseId;
  final String title;
  final DateTime dueAt;

  Json toJson() => {
    'id': id,
    'courseId': courseId,
    'title': title,
    'dueAt': dateToJson(dueAt),
  };

  @override
  bool operator ==(Object other) =>
      other is Assignment &&
      other.id == id &&
      other.courseId == courseId &&
      other.title == title &&
      other.dueAt == dueAt;

  @override
  int get hashCode => Object.hash(id, courseId, title, dueAt);

  @override
  String toString() => 'Assignment($id, due $dueAt)';
}

/// PRD §11 ERD `SUBMISSION_STATUS` (userId, assignmentId, submitted), FR-13.
final class SubmissionStatus {
  const SubmissionStatus({
    required this.userId,
    required this.assignmentId,
    required this.submitted,
  });

  factory SubmissionStatus.fromJson(Json json) => SubmissionStatus(
    userId: json['userId']! as String,
    assignmentId: json['assignmentId']! as String,
    submitted: json['submitted']! as bool,
  );

  final String userId;
  final String assignmentId;
  final bool submitted;

  Json toJson() => {
    'userId': userId,
    'assignmentId': assignmentId,
    'submitted': submitted,
  };

  @override
  bool operator ==(Object other) =>
      other is SubmissionStatus &&
      other.userId == userId &&
      other.assignmentId == assignmentId &&
      other.submitted == submitted;

  @override
  int get hashCode => Object.hash(userId, assignmentId, submitted);
}
