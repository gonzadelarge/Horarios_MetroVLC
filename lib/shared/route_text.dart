import 'package:flutter/material.dart';

import '../data/models/day_timetable.dart';
import 'connection_label.dart';
import '../l10n/l10n.dart';

/// "Más rápida" or "Menos transbordos".
String routeName(RouteChoice route) => switch (route) {
      RouteChoice.fastest => l10n.routeFastest,
      RouteChoice.fewest => l10n.routeFewest,
    };

/// Icon for a walk through a tunnel, at a change or at the start or end of a trip.
const walkIcon = Icons.directions_walk_rounded;

/// The icon of a change: [walkIcon] when it is a walk, [transferIcon] otherwise.
IconData changeIcon(ConnectionLeg change) => change.isWalk ? walkIcon : transferIcon;

/// "Ve a pie hasta Xàtiva, 5 min". [strong] marks the station name.
List<InlineSpan> walkStartSpans(TripWalk walk, TextStyle strong) =>
    boldSpans(l10n.walkStart(walk.stationName, walk.minutes), [walk.stationName], strong);

/// "Transbordo en Empalme", or for a walk "Baja en Xàtiva y ve a pie a Alacant, 5 min".
List<InlineSpan> changeSpans(ConnectionLeg change, TextStyle strong) {
  if (!change.isWalk) return boldSpans(l10n.changeAt(change.stationName), [change.stationName], strong);
  final from = change.walkFromName ?? '';
  return boldSpans(
    l10n.changeWalk(from, change.stationName, change.walkMinutes ?? 0),
    [from, change.stationName],
    strong,
  );
}

/// "Baja en Xàtiva y sigue a pie, 5 min".
List<InlineSpan> walkEndSpans(TripWalk walk, TextStyle strong) =>
    boldSpans(l10n.walkEnd(walk.stationName, walk.minutes), [walk.stationName], strong);
