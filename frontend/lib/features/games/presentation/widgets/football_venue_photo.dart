import 'package:flutter/material.dart';

import 'package:basketvibe/core/l10n/app_localizations.dart';
import 'package:basketvibe/features/games/domain/entities/football_game.dart';

enum FootballVenue {
  kfu('7+1', 1000, [
    ([5], '20:00–22:00, 22:00–00:00', false),
  ]),
  arenaIndoor('5+1', 300, [
    ([6, 7], '18:00–20:00, 20:00–22:00, 22:00–00:00', false),
    ([7], '23:00–01:00', true),
  ]),
  apshyr('5+1', 300, [
    ([1, 2, 4, 5, 6], '22:00–00:00', false),
  ]),
  arenaOutdoor('4+1', 300, [
    ([1, 2, 4, 5, 6], '20:00–22:00', false),
  ]),
  goin('4+1', 300, [
    ([3, 4], '22:00–00:00', false),
  ]),
  novotel('4+1', 350, [
    ([2], '20:00–22:00', false),
  ]);

  const FootballVenue(this.format, this.fee, this.slots);
  final String format;
  final int fee;
  final List<(List<int>, String, bool)> slots;

  static FootballVenue? forPitch(PitchPreset pitch) => switch (pitch.id) {
    'pitch1' => arenaIndoor,
    'pitch2' => apshyr,
    'pitch3' => arenaOutdoor,
    _ => null,
  };

  String label(AppLocalizations l) => switch (this) {
    kfu => l.fdVenueKfu,
    arenaIndoor => l.fdVenueIndoor,
    apshyr => l.fdVenueApshyr,
    arenaOutdoor => l.fdVenueOutdoor,
    goin => l.fdVenueGoin,
    novotel => l.fdVenueNovotel,
  };

  String location(AppLocalizations l) => switch (this) {
    kfu => l.fdVenueKfuAddress,
    apshyr => l.fdVenueApshyrAddress,
    goin => l.fdVenueGoinAddress,
    novotel => l.fdVenueNovotelAddress,
    _ => l.fdVenueUnknownAddress,
  };
}

class FootballVenuePhoto extends StatelessWidget {
  const FootballVenuePhoto(this.venue, {super.key, this.thumbnail = false});
  final FootballVenue venue;
  final bool thumbnail;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/venues/${venue.name}${thumbnail ? '-thumb' : ''}-v1.webp',
    width: double.infinity,
    height: double.infinity,
    fit: BoxFit.cover,
    excludeFromSemantics: true,
  );
}
