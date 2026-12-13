import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/domain/domain.dart';

import '../../fakes/fakes.dart';

/// Contract v0.2 (Dina's review on #2): what D1 and D3 need from the fakes.
void main() {
  final now = DateTime(2026, 12, 13, 8);
  final scenario = NoaScenario(now);

  test('every SummaryStatus has a summary in the scenario (#33)', () {
    final statuses = scenario.summaries.values.map((s) => s.status).toSet();
    expect(statuses, SummaryStatus.values.toSet());
  });

  test('scenario summaries are samples, never labelled as AI (#33)', () {
    for (final s in scenario.summaries.values) {
      expect(s.origin, SummaryOrigin.sample, reason: s.id);
    }
  });

  test('partial summary is readable; unavailable is not', () {
    final byStatus = {for (final s in scenario.summaries.values) s.status: s};
    expect(byStatus[SummaryStatus.partial]!.isReadable, isTrue);
    expect(byStatus[SummaryStatus.partial]!.today, isNotNull);
    expect(byStatus[SummaryStatus.unavailable]!.isReadable, isFalse);
  });

  test('origin survives JSON and defaults to ai when missing', () {
    const sample = LectureSummary(
      id: 's',
      lectureId: 'l',
      status: SummaryStatus.ready,
      origin: SummaryOrigin.sample,
    );
    expect(LectureSummary.fromJson(sample.toJson()), sample);
    final legacy = sample.toJson()..remove('origin');
    expect(LectureSummary.fromJson(legacy).origin, SummaryOrigin.ai);
  });

  group('FakeMyDayRepository (#31)', () {
    Future<MyDay> read(bool Function(String)? submitted) async {
      final repo = FakeMyDayRepository(clock: () => now, submitted: submitted);
      final snapshot = await repo.watchMyDay().firstWhere((s) => s is Ready);
      await repo.dispose();
      return (snapshot as Ready<MyDay>).data;
    }

    test('"מטלה 2" carries its moved deadline, like Assignments', () async {
      final day = await read(null);
      final a2 = day.upcomingAssignments.firstWhere(
        (i) => i.assignment.id == scenario.assignment2.id,
      );
      expect(a2.deadlineChanged, isTrue);
      expect(a2.previousDueAt, scenario.assignment2PreviousDueAt);
    });

    test('upcoming keeps submitted items; next skips them', () async {
      final day = await read((id) => id == scenario.assignment2.id);
      final a2 = day.upcomingAssignments.firstWhere(
        (i) => i.assignment.id == scenario.assignment2.id,
      );
      expect(a2.submitted, isTrue);
      expect(day.nextAssignment?.assignment.id, isNot(scenario.assignment2.id));
      expect(day.nextAssignment?.submitted, isFalse);
    });
  });
}
