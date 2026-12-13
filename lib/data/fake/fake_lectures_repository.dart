import 'package:ahead/data/fake/fake_store.dart';
import 'package:ahead/data/fake/noa_scenario.dart';
import 'package:ahead/data/fake/per_account.dart';
import 'package:ahead/domain/core/domain_error.dart';
import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/lecture.dart';
import 'package:ahead/domain/models/lecture_summary.dart';
import 'package:ahead/domain/repositories/lectures_repository.dart';

/// Fake [LecturesRepository] from the [NoaScenario] (US-3 states included).
class FakeLecturesRepository implements LecturesRepository {
  FakeLecturesRepository({
    DateTime Function()? clock,
    Duration latency = Duration.zero,
    String? Function()? accountId,
  }) : _store = FakeStore(clock: clock, latency: latency),
       _ratings = PerAccount(() => <String, Rating>{}, accountId: accountId) {
    final scenario = NoaScenario(_store.clock());
    _lectures = {for (final l in scenario.lectures) l.id: l};
    _summaries = scenario.summaries;
    _materials = scenario.materials;
    _syncedAt = _store.clock();
  }

  final FakeStore _store;

  /// Summary id → the account's 👍/👎 (FR-18).
  final PerAccount<Map<String, Rating>> _ratings;
  late final Map<String, Lecture> _lectures;
  late final Map<String, LectureSummary> _summaries;
  late final Map<String, List<CourseMaterial>> _materials;
  late final DateTime _syncedAt;

  SyncInfo get _sync => SyncInfo(lastUpdated: _syncedAt);

  static const Failed<Never> _notFound = Failed(
    DomainError(DomainErrorKind.notFound),
  );

  @override
  Stream<Snapshot<Lecture>> watchLecture(String lectureId) => _store.watch(() {
    final lecture = _lectures[lectureId];
    return lecture == null
        ? const Failed(DomainError(DomainErrorKind.notFound))
        : Ready(lecture, sync: _sync);
  });

  @override
  Stream<Snapshot<LectureSummary>> watchSummary(String lectureId) =>
      _store.watch(() {
        final summary = _summaries[lectureId];
        return summary == null
            ? const Failed(DomainError(DomainErrorKind.notFound))
            : Ready(
                summary.copyWith(myRating: _ratings.current[summary.id]),
                sync: _sync,
              );
      });

  @override
  Stream<Snapshot<List<CourseMaterial>>> watchMaterials(String lectureId) =>
      _store.watch(() {
        if (!_lectures.containsKey(lectureId)) {
          return const Failed(DomainError(DomainErrorKind.notFound));
        }
        final list = _materials[lectureId] ?? const [];
        return list.isEmpty ? Empty(sync: _sync) : Ready(list, sync: _sync);
      });

  @override
  Future<Result<void>> rateSummary(String summaryId, Rating rating) async {
    await _store.delay();
    if (!_summaries.values.any((s) => s.id == summaryId)) {
      return Err(_notFound.error);
    }
    _ratings.current[summaryId] = rating;
    _store.notify();
    return const Ok(null);
  }

  /// Clears the account's ratings (used by the fake "delete all data").
  void clearAll() {
    _ratings.clearCurrent();
    _store.notify();
  }

  Future<void> dispose() => _store.dispose();
}
