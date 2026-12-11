import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fakes.dart';
import 'fake_test_utils.dart';

void main() {
  group('FakeAssignmentsRepository (FR-12, FR-13, US-6)', () {
    test('lists every assignment sorted by due date', () async {
      final repo = FakeAssignmentsRepository(clock: morning);
      final snapshot = await settled(repo.watchAssignments());
      final items = (snapshot as Ready<List<AssignmentItem>>).data;
      expect(items.map((i) => i.assignment.title), [
        'מטלה 2',
        'דוח מעבדה',
        'פרויקט סופי',
      ]);
      expect(items.every((i) => !i.submitted), isTrue);
      await repo.dispose();
    });

    test('the moved deadline is exposed for the US-6 badge', () async {
      final repo = FakeAssignmentsRepository(clock: morning);
      final snapshot = await settled(repo.watchAssignments());
      final items = (snapshot as Ready<List<AssignmentItem>>).data;
      final moved = items.firstWhere((i) => i.assignment.title == 'מטלה 2');
      expect(moved.deadlineChanged, isTrue);
      expect(
        moved.assignment.dueAt.difference(moved.previousDueAt!),
        const Duration(days: 3),
      );
      expect(items.where((i) => i.deadlineChanged), hasLength(1));
      await repo.dispose();
    });

    test('mark submitted, then undo, updates watchers', () async {
      final repo = FakeAssignmentsRepository(clock: morning);
      final states = <Snapshot<List<AssignmentItem>>>[];
      final sub = repo.watchAssignments().listen(states.add);
      await flush();

      expect(
        await repo.setSubmitted('assignment-ds-2', submitted: true),
        const Ok<void>(null),
      );
      await flush();
      var items = (states.last as Ready<List<AssignmentItem>>).data;
      expect(items.first.submitted, isTrue);
      expect(repo.isSubmitted('assignment-ds-2'), isTrue);

      await repo.setSubmitted('assignment-ds-2', submitted: false);
      await flush();
      items = (states.last as Ready<List<AssignmentItem>>).data;
      expect(items.first.submitted, isFalse);
      await sub.cancel();
      await repo.dispose();
    });

    test('unknown assignment: notFound', () async {
      final repo = FakeAssignmentsRepository(clock: morning);
      expect(
        await repo.setSubmitted('nope', submitted: true),
        const Err<void>(DomainError(DomainErrorKind.notFound)),
      );
      await repo.dispose();
    });
  });
}
