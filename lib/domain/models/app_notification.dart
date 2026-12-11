import 'package:ahead/domain/core/json.dart';

/// Notification kinds (FR-14, FR-15, FR-16, US-5).
enum NotificationType {
  /// 48 h / 3 h before a due date not marked "submitted" (FR-14).
  assignmentDue,

  /// The pre-lecture summary is ready (FR-6).
  summaryReady,

  /// The post-lecture explanation + practice are ready (US-5).
  explanationReady,

  /// A deadline moved, a file changed or an announcement was posted (FR-16).
  moodleChange,
}

/// PRD §11 ERD `NOTIFICATION` (id, userId, type, text, read).
///
/// Beyond the ERD: [createdAt] (for ordering) and [targetId] (the lecture or
/// assignment the notification opens, PRD §10 S-6 "open → relevant screen").
final class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.text,
    required this.read,
    required this.createdAt,
    this.targetId,
  });

  factory AppNotification.fromJson(Json json) => AppNotification(
    id: json['id']! as String,
    userId: json['userId']! as String,
    type: enumFromJson(NotificationType.values, json['type']),
    text: json['text']! as String,
    read: json['read']! as bool,
    createdAt: dateFromJson(json['createdAt']),
    targetId: json['targetId'] as String?,
  );

  final String id;
  final String userId;
  final NotificationType type;

  /// Short, user-facing text without tokens or sensitive data.
  final String text;
  final bool read;
  final DateTime createdAt;
  final String? targetId;

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    userId: userId,
    type: type,
    text: text,
    read: read ?? this.read,
    createdAt: createdAt,
    targetId: targetId,
  );

  Json toJson() => {
    'id': id,
    'userId': userId,
    'type': type.name,
    'text': text,
    'read': read,
    'createdAt': dateToJson(createdAt),
    'targetId': targetId,
  };

  @override
  bool operator ==(Object other) =>
      other is AppNotification &&
      other.id == id &&
      other.userId == userId &&
      other.type == type &&
      other.text == text &&
      other.read == read &&
      other.createdAt == createdAt &&
      other.targetId == targetId;

  @override
  int get hashCode =>
      Object.hash(id, userId, type, text, read, createdAt, targetId);

  @override
  String toString() => 'AppNotification($id, ${type.name}, read: $read)';
}
