import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t = DateTime.utc(2026, 12, 15, 7, 15);

  group('Snapshot: the four explicit UI states', () {
    test('value equality', () {
      expect(const Loading<int>(), equals(const Loading<int>()));
      expect(
        Ready(1, sync: SyncInfo(lastUpdated: t)),
        equals(Ready(1, sync: SyncInfo(lastUpdated: t))),
      );
      expect(
        Empty<int>(sync: SyncInfo(lastUpdated: t)),
        equals(Empty<int>(sync: SyncInfo(lastUpdated: t))),
      );
      expect(
        const Failed<int>(DomainError(DomainErrorKind.network)),
        equals(const Failed<int>(DomainError(DomainErrorKind.network))),
      );
      expect(
        Ready(1, sync: SyncInfo(lastUpdated: t)),
        isNot(
          equals(Ready(1, sync: SyncInfo(lastUpdated: t, isOffline: true))),
        ),
        reason: 'offline cached data is a distinct state',
      );
    });

    test('exhaustive switch compiles over all states', () {
      String describe(Snapshot<int> s) => switch (s) {
        Loading() => 'loading',
        Ready(:final sync) => sync.isOffline ? 'offline' : 'ready',
        Empty() => 'empty',
        Failed(:final error) => 'failed:${error.kind.name}',
      };
      expect(describe(const Loading()), 'loading');
      expect(
        describe(Ready(1, sync: SyncInfo(lastUpdated: t, isOffline: true))),
        'offline',
      );
      expect(describe(Empty(sync: SyncInfo(lastUpdated: t))), 'empty');
      expect(
        describe(const Failed(DomainError(DomainErrorKind.notFound))),
        'failed:notFound',
      );
    });
  });

  group('Result', () {
    test('Ok / Err equality and isOk', () {
      expect(const Ok(3), equals(const Ok(3)));
      expect(const Ok(3).isOk, isTrue);
      const err = Err<int>(
        DomainError(
          DomainErrorKind.serviceUnavailable,
          retryAfter: Duration(minutes: 30),
        ),
      );
      expect(err.isOk, isFalse);
      expect(err.error.retryAfter, const Duration(minutes: 30));
    });
  });
}
