import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nxwv/surf_events/notifiers/surf_spot_filter_notifier.dart';
import 'package:nxwv/utils/constants.dart';
import 'package:nxwv/utils/models/surf_spot_model.dart';
import 'package:nxwv/widgets/bottom_sheet.dart';

enum SurfSpotFilter { country, region, spot }

class SurfEventFilters extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text('Filters:', style: NwTextStyles.bodyMedium.bold()),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  SurfSpotFilterBox(filter: SurfSpotFilter.country),
                  SurfSpotFilterBox(filter: SurfSpotFilter.region),
                  SurfSpotFilterBox(filter: SurfSpotFilter.spot),
                ],
              ),
            ),
          ),
          ClearFiltersButton(),
        ],
      ),
    );
  }
}

class SurfSpotFilterBox extends StatelessWidget {
  const new({
    super.key,
    required this.filter,
  });

  final SurfSpotFilter filter;

  String get _label => switch (filter) {
    SurfSpotFilter.country => 'Country',
    SurfSpotFilter.region => 'Region',
    SurfSpotFilter.spot => 'Spots',
  };

  String get _sheetTitle => switch (filter) {
    SurfSpotFilter.country => 'Countries',
    SurfSpotFilter.region => 'Regions',
    SurfSpotFilter.spot => 'Spots',
  };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => NWBottomSheet.show(
        context,
        title: _sheetTitle,
        action: ClearFiltersButton(),
        child: FilterPage(filter: filter),
      ),

      // TODO: make it like the SurfEventCards, but a pill, and glowing a SUBLTE navy blue just lighter than the backgorund
      child: Container(
        // padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: kNwBkg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
          boxShadow: [
            // Outer rim glow around the border
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.4),
              blurRadius: 8,
              spreadRadius: 0,
              offset: Offset.zero,
            ),
            // Subtle downward elevation shadow so it reads as floating above the scaffold
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              spreadRadius: -2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
          child: Text(
            _label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: NwTextStyles.bodyMedium.c(Colors.white70),
          ),
        ),
      ),
    );
  }
}

class FilterPage extends ConsumerWidget {
  const FilterPage({
    super.key,
    required this.filter,
  });

  final SurfSpotFilter filter;

  bool _isAnyVisible(Iterable<String> spotIds, Set<String> hiddenSpotIds) {
    return spotIds.any((id) => !hiddenSpotIds.contains(id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surfSpots = ref.watch(surfSpotProvider);
    final hiddenSpotIds = ref.watch(surfSpotFilterProvider);
    final filterNotifier = ref.read(surfSpotFilterProvider.notifier);

    return surfSpots.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error loading spots: $err')),
      data: (spots) {
        if (spots.isEmpty) {
          return const Center(child: Text('No spots available'));
        }

        final sortedSpots = spots.values.toList()
          ..sort((a, b) => a.name.compareTo(b.name));
        final countries = uniqueCountries(spots).toList()..sort();
        final regions = uniqueRegions(spots).toList()..sort();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: switch (filter) {
              SurfSpotFilter.country => [
                for (final country in countries)
                  FilterLabelToggle(
                    label: country,
                    isSelected: _isAnyVisible(
                      [
                        for (final s in sortedSpots)
                          if (s.country == country) s.id,
                      ],
                      hiddenSpotIds,
                    ),
                    onSelected: () => filterNotifier.toggleCountry(country),
                  ),
              ],
              SurfSpotFilter.region => [
                for (final region in regions)
                  FilterLabelToggle(
                    label: region,
                    isSelected: _isAnyVisible(
                      [
                        for (final s in sortedSpots)
                          if (s.region == region) s.id,
                      ],
                      hiddenSpotIds,
                    ),
                    onSelected: () => filterNotifier.toggleRegion(region),
                  ),
              ],
              SurfSpotFilter.spot => [
                for (final spot in sortedSpots)
                  FilterLabelToggle(
                    label: spot.name,
                    isSelected: !hiddenSpotIds.contains(spot.id),
                    onSelected: () => filterNotifier.toggleSpot(spot.id),
                  ),
              ],
            },
          ),
        );
      },
    );
  }

  Set<String> uniqueCountries(Map<String, SurfSpot> spotsById) {
    return {
      for (final spot in spotsById.values)
        if (spot.country.isNotEmpty) spot.country,
    };
  }

  Set<String> uniqueRegions(Map<String, SurfSpot> spotsById) {
    return {
      for (final spot in spotsById.values)
        if (spot.region.isNotEmpty) spot.region,
    };
  }

  Set<String> uniqueSpotNames(Map<String, SurfSpot> spotsById) {
    return {
      for (final spot in spotsById.values)
        if (spot.name.isNotEmpty) spot.name,
    };
  }
}

class FilterLabelToggle extends StatelessWidget {
  const FilterLabelToggle({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 10),

      decoration: BoxDecoration(
        color: isSelected ? kNwBkg : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isSelected
              ? kNwLBlue.withValues(alpha: 0.1)
              : Colors.transparent,
          width: 1,
        ),
        boxShadow: isSelected
            ? [
                // Outer rim glow around the border
                BoxShadow(
                  color: kNwLBlue.withValues(alpha: 0.66),
                  blurRadius: 6,
                  spreadRadius: 0,
                  offset: Offset.zero,
                ),
                // Subtle downward elevation shadow
                BoxShadow(
                  color: kNwBkg.withValues(alpha: 0.1),
                  blurRadius: 10,
                  spreadRadius: -2,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 3, 12, 6),
        child: TextButton(
          onPressed: () => onSelected(),
          style: ButtonStyle(
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.hovered)) {
                return isSelected
                    ?
                      // you're about to filter it
                      kNwPeri.withValues(alpha: 0.33)
                    :
                      //  you're about to restore this to be shown
                      kNwMint;
              }
              return isSelected
                  ? Colors.white
                  : kNwPeri.withValues(alpha: 0.33);
            }),
            textStyle: WidgetStatePropertyAll(
              NwTextStyles.bodyLarge.copyWith(color: null),
            ),
            backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            shadowColor: const WidgetStatePropertyAll(Colors.transparent),
            surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
            elevation: const WidgetStatePropertyAll(0),
            padding: const WidgetStatePropertyAll(EdgeInsets.zero),
            minimumSize: const WidgetStatePropertyAll(Size.zero),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            label,
            // inherits style from button
            // style: NwTextStyles.bodyLarge.c(
            //   isSelected ? Colors.white : kNwPeri.withValues(alpha: 0.33),
            // ),
          ),
        ),
      ),
    );
  }
}

class ClearFiltersButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surfSpotFilter = ref.watch(surfSpotFilterProvider);
    final bool hasFilters = surfSpotFilter.isNotEmpty;

    // final int? filterCount = ref.watch(surfSpotFilterCountProvider);
    final filterCount = surfSpotFilter.length;

    print('filter count $filterCount');

    return IconButton(
      tooltip: hasFilters ? 'Clear filters' : 'Unselect all',
      onPressed: () {
        if (hasFilters) {
          ref.invalidate(surfSpotFilterProvider);
        } else {
          ref.read(surfSpotFilterProvider.notifier).unselectAll();
        }
      },
      hoverColor: hasFilters
          ? kNwLBlue.withValues(alpha: 0.66)
          : kNwPeri.withValues(alpha: 0.66),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            Icons.filter_alt_off_outlined,
            color: hasFilters ? kNwFlatRed : kNwLBlue.withValues(alpha: 0.33),
          ),

          if (hasFilters)
            Positioned(
              top: -6,
              right: -6,
              child: Container(
                constraints: const BoxConstraints(minWidth: 8, minHeight: 8),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: kNwFlatRed.withValues(alpha: 0.66),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$filterCount',
                  style: const TextStyle(
                    color: kNwNavy,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
