import 'package:ahead/domain/core/json.dart';

/// 👍 / 👎 rating of a summary or explanation (FR-18).
enum Rating { up, down }

/// Lifecycle of a pre-lecture summary (FR-6, US-3, PRD §9 process diagram).
enum SummaryStatus {
  /// Being prepared, or the AI is temporarily unavailable and will retry every
  /// 30 minutes. UI: "הסיכום בהכנה" + original materials.
  preparing,

  /// Ready to read: all three parts are present.
  ready,

  /// No materials in Moodle yet. **Never** an invented summary.
  noMaterials,

  /// Gave up after 6 failed attempts. UI: "הסיכום לא זמין" + materials link.
  unavailable,

  /// Materials arrived after the lecture. Based on the syllabus topic only
  /// (PRD §14) and labelled "סיכום חלקי".
  partial,
}

/// PRD §11 ERD `SUMMARY` (id, lectureId, previous, today, link, status,
/// rating). FR-7: three parts (previous lecture · this lecture · how they
/// connect). Text is AI-generated, untrusted, and shown as plain text with the
/// "נוצר ב-AI, ייתכנו טעויות" label.
///
/// The summary itself is shared per lecture, but the rating is personal, so
/// it is exposed as [myRating] (the signed-in user's own rating).
final class LectureSummary {
  const LectureSummary({
    required this.id,
    required this.lectureId,
    required this.status,
    this.previous,
    this.today,
    this.link,
    this.myRating,
  });

  factory LectureSummary.fromJson(Json json) => LectureSummary(
    id: json['id']! as String,
    lectureId: json['lectureId']! as String,
    status: enumFromJson(SummaryStatus.values, json['status']),
    previous: json['previous'] as String?,
    today: json['today'] as String?,
    link: json['link'] as String?,
    myRating: json['myRating'] == null
        ? null
        : enumFromJson(Rating.values, json['myRating']),
  );

  final String id;
  final String lectureId;
  final SummaryStatus status;

  /// "בהרצאה הקודמת": null unless [status] is ready/partial.
  final String? previous;

  /// "היום נלמד".
  final String? today;

  /// "הקשר ביניהם".
  final String? link;
  final Rating? myRating;

  bool get isReadable =>
      status == SummaryStatus.ready || status == SummaryStatus.partial;

  LectureSummary copyWith({SummaryStatus? status, Rating? myRating}) =>
      LectureSummary(
        id: id,
        lectureId: lectureId,
        status: status ?? this.status,
        previous: previous,
        today: today,
        link: link,
        myRating: myRating ?? this.myRating,
      );

  Json toJson() => {
    'id': id,
    'lectureId': lectureId,
    'status': status.name,
    'previous': previous,
    'today': today,
    'link': link,
    'myRating': myRating?.name,
  };

  @override
  bool operator ==(Object other) =>
      other is LectureSummary &&
      other.id == id &&
      other.lectureId == lectureId &&
      other.status == status &&
      other.previous == previous &&
      other.today == today &&
      other.link == link &&
      other.myRating == myRating;

  @override
  int get hashCode =>
      Object.hash(id, lectureId, status, previous, today, link, myRating);

  @override
  String toString() => 'LectureSummary($id, ${status.name})';
}
