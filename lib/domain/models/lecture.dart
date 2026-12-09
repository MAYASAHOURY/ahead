import 'package:ahead/domain/core/json.dart';

/// PRD §11 ERD `LECTURE` (id, courseId, start, number, topic).
///
/// Beyond the ERD: optional [end] (needed for "lecture happening now", FR-8)
/// and [location] (shown on the My Day card in the S-2 wireframe).
final class Lecture {
  const Lecture({
    required this.id,
    required this.courseId,
    required this.start,
    required this.number,
    required this.topic,
    this.end,
    this.location,
  });

  factory Lecture.fromJson(Json json) => Lecture(
    id: json['id']! as String,
    courseId: json['courseId']! as String,
    start: dateFromJson(json['start']),
    number: json['number']! as int,
    topic: json['topic']! as String,
    end: optionalDateFromJson(json['end']),
    location: json['location'] as String?,
  );

  final String id;
  final String courseId;
  final DateTime start;
  final int number;
  final String topic;
  final DateTime? end;
  final String? location;

  /// FR-8: a lecture is "happening now" between [start] and [end]. Without an
  /// end time it's assumed to last [defaultDuration].
  bool isHappeningAt(DateTime moment) =>
      !moment.isBefore(start) &&
      moment.isBefore(end ?? start.add(defaultDuration));

  static const Duration defaultDuration = Duration(minutes: 90);

  Json toJson() => {
    'id': id,
    'courseId': courseId,
    'start': dateToJson(start),
    'number': number,
    'topic': topic,
    'end': end == null ? null : dateToJson(end!),
    'location': location,
  };

  @override
  bool operator ==(Object other) =>
      other is Lecture &&
      other.id == id &&
      other.courseId == courseId &&
      other.start == start &&
      other.number == number &&
      other.topic == topic &&
      other.end == end &&
      other.location == location;

  @override
  int get hashCode =>
      Object.hash(id, courseId, start, number, topic, end, location);

  @override
  String toString() => 'Lecture($id, #$number, $start)';
}

/// PRD §11 ERD `MATERIAL` (id, lectureId, title, url, updatedAt).
/// Named `CourseMaterial` to avoid clashing with Flutter's `Material`.
final class CourseMaterial {
  const CourseMaterial({
    required this.id,
    required this.lectureId,
    required this.title,
    required this.url,
    required this.updatedAt,
  });

  factory CourseMaterial.fromJson(Json json) => CourseMaterial(
    id: json['id']! as String,
    lectureId: json['lectureId']! as String,
    title: json['title']! as String,
    url: json['url']! as String,
    updatedAt: dateFromJson(json['updatedAt']),
  );

  final String id;
  final String lectureId;
  final String title;

  /// Opened only in the system browser (never rendered in-app).
  final String url;
  final DateTime updatedAt;

  Json toJson() => {
    'id': id,
    'lectureId': lectureId,
    'title': title,
    'url': url,
    'updatedAt': dateToJson(updatedAt),
  };

  @override
  bool operator ==(Object other) =>
      other is CourseMaterial &&
      other.id == id &&
      other.lectureId == lectureId &&
      other.title == title &&
      other.url == url &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(id, lectureId, title, url, updatedAt);
}
