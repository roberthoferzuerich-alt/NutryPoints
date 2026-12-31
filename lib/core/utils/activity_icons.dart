import 'package:flutter/material.dart';

/// Constant O(1) lookup table for persisted activity icon code points.
class ActivityIcons {
  ActivityIcons._();

  static final Map<int, IconData> _byCodePoint = {
    Icons.pets_rounded.codePoint: Icons.pets_rounded,
    Icons.pets.codePoint: Icons.pets,
    Icons.directions_bike_rounded.codePoint: Icons.directions_bike_rounded,
    Icons.directions_run_rounded.codePoint: Icons.directions_run_rounded,
    Icons.directions_walk_rounded.codePoint: Icons.directions_walk_rounded,
    Icons.hiking_rounded.codePoint: Icons.hiking_rounded,
    Icons.bolt_rounded.codePoint: Icons.bolt_rounded,
    Icons.pedal_bike_rounded.codePoint: Icons.pedal_bike_rounded,
    Icons.pool_rounded.codePoint: Icons.pool_rounded,
    Icons.rowing_rounded.codePoint: Icons.rowing_rounded,
    Icons.fitness_center_rounded.codePoint: Icons.fitness_center_rounded,
    Icons.sports_gymnastics_rounded.codePoint: Icons.sports_gymnastics_rounded,
    Icons.local_fire_department_rounded.codePoint:
        Icons.local_fire_department_rounded,
    Icons.self_improvement_rounded.codePoint: Icons.self_improvement_rounded,
    Icons.sports_soccer_rounded.codePoint: Icons.sports_soccer_rounded,
    Icons.sports_basketball_rounded.codePoint: Icons.sports_basketball_rounded,
    Icons.sports_tennis_rounded.codePoint: Icons.sports_tennis_rounded,
    Icons.sports_handball_rounded.codePoint: Icons.sports_handball_rounded,
    Icons.sports_score_rounded.codePoint: Icons.sports_score_rounded,
    Icons.sports_volleyball_rounded.codePoint: Icons.sports_volleyball_rounded,
    Icons.sports_mma_rounded.codePoint: Icons.sports_mma_rounded,
    Icons.music_note_rounded.codePoint: Icons.music_note_rounded,
    Icons.roller_skating_rounded.codePoint: Icons.roller_skating_rounded,
    Icons.downhill_skiing_rounded.codePoint: Icons.downhill_skiing_rounded,
    Icons.grass_rounded.codePoint: Icons.grass_rounded,
    Icons.cleaning_services_rounded.codePoint: Icons.cleaning_services_rounded,
  };

  static IconData fromCodePoint(int codePoint) {
    return _byCodePoint[codePoint] ?? Icons.directions_run_rounded;
  }
}
