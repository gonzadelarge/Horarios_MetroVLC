import 'package:flutter/material.dart';

import '../data/models/day_timetable.dart';
import 'connection_label.dart';

/// "Más rápida" or "Menos transbordos".
String routeName(RouteChoice route) => switch (route) {
      RouteChoice.fastest => 'Más rápida',
      RouteChoice.fewest => 'Menos transbordos',
    };

/// Icon for a walk through a tunnel, at a change or at the start or end of a trip.
const walkIcon = Icons.directions_walk_rounded;

/// The icon of a change: [walkIcon] when it is a walk, [transferIcon] otherwise.
IconData changeIcon(ConnectionLeg change) => change.isWalk ? walkIcon : transferIcon;

/// "Ve a pie hasta Xàtiva, 5 min". [strong] marks the station name.
List<InlineSpan> walkStartSpans(TripWalk walk, TextStyle strong) => [
      const TextSpan(text: 'Ve a pie hasta '),
      TextSpan(text: walk.stationName, style: strong),
      TextSpan(text: ', ${walk.minutes} min'),
    ];

/// "Transbordo en Empalme", or for a walk "Baja en Xàtiva y ve a pie a Alacant, 5 min".
List<InlineSpan> changeSpans(ConnectionLeg change, TextStyle strong) => change.isWalk
    ? [
        const TextSpan(text: 'Baja en '),
        TextSpan(text: change.walkFromName, style: strong),
        const TextSpan(text: ' y ve a pie a '),
        TextSpan(text: change.stationName, style: strong),
        TextSpan(text: ', ${change.walkMinutes} min'),
      ]
    : [
        const TextSpan(text: 'Transbordo en '),
        TextSpan(text: change.stationName, style: strong),
      ];

/// "Baja en Xàtiva y sigue a pie, 5 min".
List<InlineSpan> walkEndSpans(TripWalk walk, TextStyle strong) => [
      const TextSpan(text: 'Baja en '),
      TextSpan(text: walk.stationName, style: strong),
      TextSpan(text: ' y sigue a pie, ${walk.minutes} min'),
    ];
