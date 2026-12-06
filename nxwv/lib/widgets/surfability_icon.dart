import 'package:flutter/material.dart';
import 'package:nxwv/utils/constants.dart';
import 'package:nxwv/utils/models/surf_event_model.dart';
import 'package:nxwv/widgets/hourly_score_bar_chart.dart';

/*

Illustrates how surfable the spot/day is:
Surfability label
plus a SurfQuality chart for the spot/day by hour

*/

class SurfabilityIcon extends StatelessWidget {
  const SurfabilityIcon({
    super.key,
    required this.surfEvent,
  });

  final SurfEvent surfEvent;

  @override
  Widget build(BuildContext context) {
    final Surfability surfability = surfEvent.label;
    // final Map<DateTime, double>? hourlyScores = surfEvent.hourlyScores;
    // final Map<DateTime, HourlyNotes>? hourlyNotes = surfEvent.hourlyNotes;

    final name = surfability.name;
    final color = surfability.color;

    return Container(
      // alignment: const Alignment(0.2, 0.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        // crossAxisAlignment: CrossAxisAlignment.end,
        // textBaseline: TextBaseline.ideographic,
        children: [
          // Surfability Label
          Text(name, style: NwTextStyles.bodyMedium.c(color).bold()),

          // BAR
          HourlyScoreBarChart(surfEvent: surfEvent),
        ],
      ),
    );
  }
}
