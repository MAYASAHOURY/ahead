import 'package:ahead/domain/core/snapshot.dart';

/// Monday 15 Dec 2026, 08:30 local: before Noa's 10:00 lecture.
DateTime morning() => DateTime(2026, 12, 15, 8, 30);

/// Same day, 20:00: the PRD §8 "evening before" moment.
DateTime evening() => DateTime(2026, 12, 15, 20);

/// First non-loading state of a watch stream.
Future<Snapshot<T>> settled<T>(Stream<Snapshot<T>> stream) =>
    stream.firstWhere((s) => s is! Loading<T>);

/// Lets pending async generators and timers run.
Future<void> flush() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

/// "HH:MM" as shown in "עודכן לאחרונה ב-HH:MM".
String hhmm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
