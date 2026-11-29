import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nxwv/utils/models/surf_event_model.dart';
import 'package:nxwv/utils/repos/surf_event_repo.dart';

class SurfEventService {
  SurfEventService(this.ref);
  final Ref ref;

  SurfEventRepo get surfEventRepo => ref.read(surfEventRepoProvider);

  // stream LATEST run at
  Stream<DateTime?> streamLatestRunAt() => surfEventRepo
      .surfEventQuery()
      .orderBy('run_at', descending: true)
      .limit(1)
      .snapshots()
      // .map((s) => s.docs.isEmpty ? null : s.docs.first.data().runAt)
      .map((s) {
        print(
          'latest: ${s.docs.length} docs, fromCache=${s.metadata.isFromCache}',
        );
        if (s.docs.isEmpty) return null;
        final run = s.docs.first.data().runAt;
        print('latest runAt = $run');
        return run;
      })
      .distinct(); // don't restart downstream unless the value actually changes

  //
  // all events for latest runAt
  Query<SurfEvent> queryDailySurfEvents(DateTime runAt) {
    final Query<SurfEvent> query = surfEventRepo
        .surfEventQuery()
        // .where('run_at', isGreaterThanOrEqualTo: cutoff)
        .where('run_at', isGreaterThanOrEqualTo: Timestamp.fromDate(runAt))
        .orderBy('run_at', descending: true);

    return query;
  }

  Stream<List<SurfEvent>> streamDailySurfEvents(DateTime runAt) {
    final Query<SurfEvent> query = queryDailySurfEvents(runAt);
    final dailySurfEventsStream = surfEventRepo.watchSurfEventQuery(query);
    return dailySurfEventsStream;
  }
}

final surfEventServiceProvider = Provider<SurfEventService>(
  isAutoDispose: true,
  (ref) {
    final surfEventService = SurfEventService(ref);
    return surfEventService;
  },
);

final latestRunAtProvider = StreamProvider<DateTime?>((ref) {
  return ref.watch(surfEventServiceProvider).streamLatestRunAt();
});
