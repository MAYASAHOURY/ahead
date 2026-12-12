import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fakes.dart';
import 'fake_test_utils.dart';

void main() {
  final s = NoaScenario(morning());

  group('FakeLecturesRepository (FR-6, FR-7, FR-18, US-3)', () {
    test('US-3 normal: ready summary has all three parts', () async {
      final repo = FakeLecturesRepository(clock: morning);
      final summary =
          (await settled(repo.watchSummary(s.dsLecture7.id))
                  as Ready<LectureSummary>)
              .data;
      expect(summary.status, SummaryStatus.ready);
      expect(summary.isReadable, isTrue);
      expect(summary.previous, isNotEmpty);
      expect(summary.today, isNotEmpty);
      expect(summary.link, isNotEmpty);
      await repo.dispose();
    });

    test(
      'US-3 error: "in preparation" + original materials available',
      () async {
        final repo = FakeLecturesRepository(clock: morning);
        final summary =
            (await settled(repo.watchSummary(s.osLecture4.id))
                    as Ready<LectureSummary>)
                .data;
        expect(summary.status, SummaryStatus.preparing);
        expect(summary.isReadable, isFalse);
        final materials = await settled(repo.watchMaterials(s.osLecture4.id));
        expect((materials as Ready<List<CourseMaterial>>).data, isNotEmpty);
        expect(
          materials.data.every((m) => m.url.startsWith('https://')),
          isTrue,
          reason: 'HTTPS only',
        );
        await repo.dispose();
      },
    );

    test(
      'US-3 edge: no materials → noMaterials, never an invented summary',
      () async {
        final repo = FakeLecturesRepository(clock: morning);
        final summary =
            (await settled(repo.watchSummary(s.osLecture5.id))
                    as Ready<LectureSummary>)
                .data;
        expect(summary.status, SummaryStatus.noMaterials);
        expect([
          summary.previous,
          summary.today,
          summary.link,
        ], everyElement(isNull));
        expect(
          await settled(repo.watchMaterials(s.osLecture5.id)),
          isA<Empty<List<CourseMaterial>>>(),
        );
        await repo.dispose();
      },
    );

    test('unknown lecture → notFound', () async {
      final repo = FakeLecturesRepository(clock: morning);
      const notFound = DomainError(DomainErrorKind.notFound);
      expect(
        await settled(repo.watchLecture('nope')),
        const Failed<Lecture>(notFound),
      );
      expect(
        await settled(repo.watchSummary('nope')),
        const Failed<LectureSummary>(notFound),
      );
      expect(
        await settled(repo.watchMaterials('nope')),
        const Failed<List<CourseMaterial>>(notFound),
      );
      expect(
        await repo.rateSummary('nope', Rating.up),
        const Err<void>(notFound),
      );
      await repo.dispose();
    });

    test('rating (FR-18) is stored and re-emitted', () async {
      final repo = FakeLecturesRepository(clock: morning);
      final states = <Snapshot<LectureSummary>>[];
      final sub = repo.watchSummary(s.dsLecture6.id).listen(states.add);
      await flush();
      expect(
        await repo.rateSummary('summary-ds-6', Rating.down),
        const Ok<void>(null),
      );
      await flush();
      expect((states.last as Ready<LectureSummary>).data.myRating, Rating.down);
      await sub.cancel();
      await repo.dispose();
    });

    test('lecture details include time and room for the My Day card', () async {
      final repo = FakeLecturesRepository(clock: morning);
      final lecture =
          (await settled(repo.watchLecture(s.dsLecture6.id)) as Ready<Lecture>)
              .data;
      expect(lecture.start, DateTime(2026, 12, 15, 10));
      expect(lecture.location, 'חדר 204');
      await repo.dispose();
    });
  });
}
