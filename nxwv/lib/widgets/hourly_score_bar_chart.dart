// import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:nxwv/utils/constants.dart';
import 'package:nxwv/utils/helpers.dart';

import 'dart:math' as math;

import 'package:nxwv/utils/models/surf_event_model.dart';

class HourlyScoreBarChart extends StatefulWidget {
  const HourlyScoreBarChart({
    super.key,
    required this.surfEvent,
    this.startHour = 5,
    this.endHour = 21,
    this.width = 80,
    this.height = 30,
    this.emptyColor = const Color(0x14808080),
    this.useLocalTime = true,
  }) : assert(endHour >= startHour);

  final SurfEvent surfEvent;
  final int startHour;
  final int endHour;
  final double width;
  final double height;
  final Color emptyColor;
  final bool useLocalTime;

  @override
  State<HourlyScoreBarChart> createState() => _HourlyScoreBarChartState();
}

class _HourlyScoreBarChartState extends State<HourlyScoreBarChart> {
  int? _hoveredHour;
  double? _hoveredDx;

  int? _hourAtDx(double dx, int slotCount) {
    if (slotCount <= 0 || widget.width <= 0) return null;
    const gap = 1.5;
    final slotWidth = (widget.width - gap * (slotCount - 1)) / slotCount;
    final step = slotWidth + gap;
    if (step <= 0 || dx < 0 || dx > widget.width) return null;

    final index = (dx / step).floor().clamp(0, slotCount - 1);
    final slotStart = index * step;
    final barWidth = math.max(1.5, slotWidth);

    // Only trigger when hovering inside the bar/slot rather than a wide gap
    if (dx > slotStart + math.max(barWidth, slotWidth)) return null;
    return widget.startHour + index;
  }

  @override
  Widget build(BuildContext context) {
    final Map<DateTime, double>? hourlyScores = widget.surfEvent.hourlyScores;
    final Map<DateTime, HourlyNotes>? hourlyNotes =
        widget.surfEvent.hourlyNotes;

    final Map<int, double> scoresByHour = {};
    if (hourlyScores != null) {
      for (final entry in hourlyScores.entries) {
        final dt = widget.useLocalTime
            ? entry.key.toLocal()
            : entry.key.toUtc();
        if (dt.hour >= widget.startHour && dt.hour <= widget.endHour) {
          scoresByHour[dt.hour] = entry.value;
        }
      }
    }

    final Map<int, HourlyNotes> notesByHour = {};
    if (hourlyNotes != null) {
      for (final entry in hourlyNotes.entries) {
        final dt = widget.useLocalTime
            ? entry.key.toLocal()
            : entry.key.toUtc();
        if (dt.hour >= widget.startHour && dt.hour <= widget.endHour) {
          notesByHour[dt.hour] = entry.value;
        }
      }
    }

    final slotCount = widget.endHour - widget.startHour + 1;
    final hoveredScore = _hoveredHour != null
        ? scoresByHour[_hoveredHour!]
        : null;

    // should there be a tooltip?
    final bool tooltipText = hoveredScore == null ? false : true;

    final double? hourlyScore = _hoveredHour != null
        ? scoresByHour[_hoveredHour!]
        : null;
    final Surfability hourlySurfabilityScore = hourlyScore == null
        ? widget.surfEvent.label
        : Surfability.fromPeakScore(hourlyScore);

    // extract the notes
    final HourlyNotes? hourlyNote = _hoveredHour != null
        ? notesByHour[_hoveredHour!]
        : null;

    final String? goodNotesText = (hourlyNote?.good.isEmpty ?? true)
        ? null
        : hourlyNote?.good.join(', ');
    final String? badNotesText = (hourlyNote?.bad.isEmpty ?? true)
        ? null
        : hourlyNote?.bad.join(', ');

    return MouseRegion(
      onHover: (event) {
        final hour = _hourAtDx(event.localPosition.dx, slotCount);
        if (hour != _hoveredHour || event.localPosition.dx != _hoveredDx) {
          setState(() {
            _hoveredHour = hour;
            _hoveredDx = event.localPosition.dx;
          });
        }
      },
      onExit: (_) {
        if (_hoveredHour != null) {
          setState(() {
            _hoveredHour = null;
            _hoveredDx = null;
          });
        }
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          SizedBox(
            width: widget.width,
            height: widget.height,
            child: CustomPaint(
              size: Size(widget.width, widget.height),
              painter: _HourlyBarPainter(
                scoresByHour: scoresByHour,
                startHour: widget.startHour,
                endHour: widget.endHour,
                emptyColor: widget.emptyColor,
                hoveredHour: _hoveredHour,
              ),
            ),
          ),

          // Surfability Tooltip
          if (tooltipText &&
              _hoveredDx != null &&
              (badNotesText != null || goodNotesText != null))
            Positioned(
              bottom: widget.height + 6,
              left: (_hoveredDx! - 40).clamp(-40.0, widget.width),
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: kNwBkg.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_hoveredHour != null)
                        Text(
                          // hourlySurfabilityScore.name,
                          convertMilitaryToTimeFormat(_hoveredHour!),
                          style: NwTextStyles.bodyLarge.c(
                            hourlySurfabilityScore.color,
                          ),
                        ),
                      // ENCOURAGEMENT
                      if (goodNotesText != null)
                        Text(
                          'with ${formatSnakeToSpaced(goodNotesText)}',
                          maxLines: 1,
                          softWrap: false,
                          style: NwTextStyles.bodySmall.c(Colors.white),
                        ),
                      // WARNINGS
                      if (badNotesText != null)
                        Text(
                          'but ${formatSnakeToSpaced(badNotesText)}',
                          maxLines: 1,
                          softWrap: false,
                          style: NwTextStyles.bodySmall.c(Colors.white),
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HourlyBarPainter extends CustomPainter {
  _HourlyBarPainter({
    required this.scoresByHour,
    required this.startHour,
    required this.endHour,
    required this.emptyColor,
    this.hoveredHour,
  });

  final Map<int, double> scoresByHour;
  final int startHour;
  final int endHour;
  final Color emptyColor;
  final int? hoveredHour;

  @override
  void paint(Canvas canvas, Size size) {
    final slotCount = endHour - startHour + 1;
    if (slotCount <= 0 || size.width <= 0 || size.height <= 0) return;

    const gap = 1.5;
    final slotWidth = (size.width - gap * (slotCount - 1)) / slotCount;
    final barWidth = math.max(1.5, slotWidth);

    final hasData = scoresByHour.isNotEmpty;
    final minScore = hasData
        ? scoresByHour.values.reduce((a, b) => a < b ? a : b)
        : 0.0;
    final maxScore = hasData
        ? scoresByHour.values.reduce((a, b) => a > b ? a : b)
        : 100.0;
    final span = maxScore - minScore;

    final trackPaint = Paint()..color = emptyColor;
    final barPaint = Paint();
    final radius = Radius.circular(math.min(2.0, barWidth / 2));

    for (var i = 0; i < slotCount; i++) {
      final hour = startHour + i;
      final x = i * (slotWidth + gap);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, barWidth, size.height),
          radius,
        ),
        trackPaint,
      );

      final score = scoresByHour[hour];
      if (score != null) {
        final normalized = span > 0 ? (score - minScore) / span : 1.0;
        final ratio = 0.2 + 0.8 * normalized.clamp(0.0, 1.0);
        final barHeight = math.max(2.0, size.height * ratio);
        final y = size.height - barHeight;

        barPaint.color = Surfability.fromPeakScore(score).color;

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, barWidth, barHeight),
            radius,
          ),
          barPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HourlyBarPainter oldDelegate) {
    return oldDelegate.scoresByHour != scoresByHour ||
        oldDelegate.startHour != startHour ||
        oldDelegate.endHour != endHour ||
        oldDelegate.emptyColor != emptyColor ||
        oldDelegate.hoveredHour != hoveredHour;
  }
}
