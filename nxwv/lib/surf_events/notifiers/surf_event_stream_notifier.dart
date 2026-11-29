import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nxwv/utils/models/surf_event_model.dart';
import 'package:nxwv/utils/services/surf_event_service.dart';

class SurfEventsStreamNotifier extends StreamNotifier<List<SurfEvent>> {
  @override
  Stream<List<SurfEvent>> build() async* {
    // Rebuilds (and cancels the old stream) whenever a new run_at appears.
    final latestRunAt = ref.watch(latestRunAtProvider).value;
    print('latestRunAt: $latestRunAt');
    if (latestRunAt == null) {
      yield const [];
      return;
    }
    yield* ref
        .watch(surfEventServiceProvider)
        .streamDailySurfEvents(latestRunAt);
  }
}

final surfEventsStreamProvider =
    StreamNotifierProvider<SurfEventsStreamNotifier, List<SurfEvent>>(
      isAutoDispose: false,
      SurfEventsStreamNotifier.new,
    );
