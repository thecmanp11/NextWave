import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nxwv/utils/constants.dart';

/*
firestore data model ideas:
just a SPOT model... so a doc per spot
  THEN SPOT has a SurfEvents var which is a list of dict (SurfEvent)
*/

enum Surfability {
  surfschool('Surf School Slop', 1, kNwPeri),
  surfable('Surfable', 2, kNwLBlue),
  // TODO: maybe Surfable - small and - strong
  works('Works', 3, kNwSurf),
  on('ON!', 4, kNwMint);

  const Surfability(this.name, this.rank, this.color);
  final String name;
  final int rank;
  final Color color;

  static Surfability fromPeakScore(double score) {
    if (score < 35.0) return Surfability.surfschool;
    if (score < 55.0) return Surfability.surfable;
    if (score < 75.0) return Surfability.works;
    return Surfability.on;
  }
}

class SurfEvent {
  const SurfEvent({
    required this.runAt,
    required this.spot,
    required this.start,
    required this.end,
    required this.peakTime,
    required this.peakScore,
    required this.meanScore,
    required this.label,
    required this.surfableHours,
    this.hourlyScores,
    this.hourlyNotes = const {},
  });

  // datetime stamp on which this batch was run
  final DateTime runAt;
  final String spot;
  final DateTime start;
  final DateTime end;
  final DateTime peakTime;
  final double peakScore;
  final double meanScore;
  final Surfability label;
  final int surfableHours;
  final Map<DateTime, double>? hourlyScores;
  final Map<DateTime, HourlyNotes> hourlyNotes;

  factory SurfEvent.fromJson(Map<String, dynamic> json) {
    // hourly_scores
    final rawHourly = json['hourly_scores'] as Map<String, dynamic>?;
    final parsedHourly = rawHourly?.map(
      (key, value) => MapEntry(
        DateTime.parse(key),
        (value as num).toDouble(),
      ),
    );

    // hourly_notes
    final rawNotes = json['hourly_notes'] as Map<String, dynamic>?;
    final parsedNotes = rawNotes == null
        ? const <DateTime, HourlyNotes>{}
        : <DateTime, HourlyNotes>{
            for (final entry in rawNotes.entries)
              DateTime.parse(entry.key): HourlyNotes.fromJson(
                entry.value as Map<String, dynamic>,
              ),
          };

    // Accepts a Firestore Timestamp or an ISO-8601 string.
    DateTime parseDate(Object? v) => switch (v) {
      Timestamp t => t.toDate().toUtc(),
      String s => DateTime.parse(s),
      _ => throw FormatException(
        'SurfEvent parseDate: Unsupported date value - $v',
      ),
    };

    return SurfEvent(
      // runAt: DateTime.parse(json['run_at'] as String),
      runAt: parseDate(json['run_at']),
      spot: json['spot'] as String,
      start: DateTime.parse(json['start'] as String),
      end: DateTime.parse(json['end'] as String),
      peakTime: DateTime.parse(json['peak_time'] as String),
      peakScore: (json['peak_score'] as num).toDouble(),
      meanScore: (json['mean_score'] as num).toDouble(),
      // label: json['label'] as String,
      label: Surfability.fromPeakScore((json['peak_score'] as num).toDouble()),
      surfableHours: (json['surfable_hours'] as num).toInt(),
      hourlyScores: parsedHourly,
      hourlyNotes: parsedNotes,
    );
  }
}

class HourlyNotes {
  const HourlyNotes({
    this.good = const [],
    this.bad = const [],
  });

  final List<String> good;
  final List<String> bad;

  factory HourlyNotes.fromJson(Map<String, dynamic> json) {
    return HourlyNotes(
      good: (json['good'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      bad: (json['bad'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

String formatSnakeToSpacedCamel(String tag, {bool titleCase = true}) {
  final parts = tag.split('_').where((part) => part.isNotEmpty).map((part) {
    final lower = part.toLowerCase();
    if (!titleCase) return lower;
    return '${lower[0].toUpperCase()}${lower.substring(1)}';
  });
  return parts.join(' ');
}

String formatSnakeToSpaced(String tag) {
  return tag
      .split('_')
      .where((part) => part.isNotEmpty)
      .map((part) => part.toLowerCase())
      .join(' ');
}
