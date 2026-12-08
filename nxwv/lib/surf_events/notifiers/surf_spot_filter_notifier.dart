import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nxwv/utils/models/surf_spot_model.dart';

class SurfSpotFilterNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void unselectAll() {
    final spotsById = ref.read(surfSpotProvider).value;
    if (spotsById == null || spotsById.isEmpty) return;

    state = {
      ...state,
      ...spotsById.keys,
    };
  }

  void toggleSpot(String spotId) {
    final next = {...state};
    if (!next.add(spotId)) {
      next.remove(spotId);
    }
    state = next;
  }

  void toggleRegion(String region) {
    final spotsById = ref.read(surfSpotProvider).value;
    if (spotsById == null || spotsById.isEmpty) return;

    final matchingIds = [
      for (final spot in spotsById.values)
        if (spot.region == region) spot.id,
    ];
    if (matchingIds.isEmpty) return;

    _toggleGroup(matchingIds);
  }

  void toggleCountry(String country) {
    final spotsById = ref.read(surfSpotProvider).value;
    if (spotsById == null || spotsById.isEmpty) return;

    final matchingIds = [
      for (final spot in spotsById.values)
        if (spot.country == country) spot.id,
    ];
    if (matchingIds.isEmpty) return;

    _toggleGroup(matchingIds);
  }

  void _toggleGroup(List<String> spotIds) {
    final next = {...state};
    final allHidden = spotIds.every(next.contains);
    if (allHidden) {
      next.removeAll(spotIds);
    } else {
      next.addAll(spotIds);
    }
    state = next;
  }

  void showAll() => state = const {};
}

final surfSpotFilterProvider =
    NotifierProvider<SurfSpotFilterNotifier, Set<String>>(
      SurfSpotFilterNotifier.new,
    );
