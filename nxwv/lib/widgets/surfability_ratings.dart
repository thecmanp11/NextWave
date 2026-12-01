import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:nxwv/utils/constants.dart';
import 'package:nxwv/utils/models/surf_event_model.dart';

class SurfabilityRatings extends StatefulWidget {
  const SurfabilityRatings({super.key}); // was `const new(...)`

  @override
  State<SurfabilityRatings> createState() => _SurfabilityRatingsState();
}

class _SurfabilityRatingsState extends State<SurfabilityRatings> {
  int? _selected;

  // one source of truth: title, color and description stay together
  final _ratings = <({String title, Color color, String description})>[
    (
      title: 'Surf School Slop',
      color: Surfability.surfschool.color,
      description: 'sloppy, small, mushy',
    ),
    (
      title: 'Surfable',
      color: Surfability.surfable.color,
      description:
          "though this is a bare minimum rating, don't count it out to be small. "
          'this could be TOO big or powerful to truly be working for the spot, '
          'but it is technically surfable if you wanted to get sloshed. '
          "However, it could also mean it's pretty small and just barely surfable",
    ),
    (
      title: 'Works',
      color: Surfability.works.color,
      description: 'this will be nice quality surf!',
    ),
    (
      title: 'ON!!',
      color: Surfability.on.color,
      description: 'GO!!!',
    ),
  ];

  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
      _scroll.jumpTo(_scroll.position.minScrollExtent);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;

    return Container(
      width: MediaQuery.sizeOf(context).width * 0.9, // 90% of the screen width
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 44, // a horizontal ListView needs a bounded height
            child: ScrollConfiguration(
              // Flutter web ignores mouse-drag scrolling by default; this enables it
              behavior: ScrollConfiguration.of(context).copyWith(
                dragDevices: {
                  PointerDeviceKind.touch,
                  PointerDeviceKind.mouse,
                  PointerDeviceKind.trackpad,
                },
              ),
              child: ListView.separated(
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                itemCount: _ratings.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, i) =>
                    _ratingTitle(_ratings[i].title, _ratings[i].color, i),
              ),
            ),
          ),
          if (selected != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_ratings[selected].description),
            ),
        ],
      ),
    );
  }

  Widget _ratingTitle(String title, Color color, int index) {
    final isSelected = _selected == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selected = isSelected ? null : index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          // transparent (not absent) border when unselected, so nothing shifts on tap
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          title,
          style: NwTextStyles.bodyMedium.c(color).bold(),
        ),
      ),
    );
  }
}
