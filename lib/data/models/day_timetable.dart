import '../../core/time_format.dart';
import 'departure.dart';

/// Which route the API picks when there is more than one: the one that arrives
/// first or the one with fewer trains. The API's default is [fastest].
enum RouteChoice {
  fastest,
  fewest;

  static RouteChoice parse(Object? value) => value == 'fewest' ? fewest : RouteChoice.fastest;
}

/// A walk through a tunnel at the start or the end of a trip (Xàtiva or Bailén to
/// Alacant). [stationId] is the station at the other end of the tunnel: where the first
/// train leaves, or where the last train ends.
class TripWalk {
  const TripWalk({required this.stationId, required this.stationName, required this.minutes});

  final int stationId;
  final String stationName;
  final int minutes;

  static TripWalk? fromJson(Object? json) {
    if (json is! Map) return null;
    return TripWalk(
      stationId: json['stationId'] as int,
      stationName: (json['stationName'] as String).trim(),
      minutes: (json['minutes'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {'stationId': stationId, 'stationName': stationName, 'minutes': minutes};
}

/// The next train of a trip, after a change.
class ConnectionLeg {
  const ConnectionLeg({
    required this.stationId,
    required this.stationName,
    required this.rideMinutes,
    required this.departures,
    required this.destinations,
    this.walkFromId,
    this.walkFromName,
    this.walkMinutes,
  });

  /// The station where this train leaves ([Station.id]).
  final int stationId;
  final String stationName;

  /// Minutes on the train before this one. Null when the API did not send it.
  final int? rideMinutes;

  /// Departures from [stationId] on the same service date, sorted.
  final List<Departure> departures;
  final List<String> destinations;

  /// Set when the change is a walk through a tunnel: the train before this one ends
  /// at [walkFromName], and the walk to [stationName] takes [walkMinutes].
  final int? walkFromId;
  final String? walkFromName;
  final int? walkMinutes;

  bool get isWalk => walkFromName != null && walkMinutes != null;

  factory ConnectionLeg.fromJson(Map json, DateTime day) => ConnectionLeg(
        stationId: json['stationId'] as int,
        stationName: (json['stationName'] as String).trim(),
        rideMinutes: (json['rideMinutes'] as num?)?.toInt(),
        departures: DayTimetable._departures(json['departures'], day),
        destinations: ((json['destinations'] as List?) ?? const []).cast<String>(),
        walkFromId: json['walkFromId'] as int?,
        walkFromName: (json['walkFromName'] as String?)?.trim(),
        walkMinutes: (json['walkMinutes'] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        'stationId': stationId,
        'stationName': stationName,
        'rideMinutes': rideMinutes,
        'departures': departures.map((d) => d.toJson()).toList(),
        'destinations': destinations,
        if (walkFromId != null) 'walkFromId': walkFromId,
        if (walkFromName != null) 'walkFromName': walkFromName,
        if (walkMinutes != null) 'walkMinutes': walkMinutes,
      };
}

/// The shape of a trip, without times: the changes in order and the walks at the
/// start and end. Empty for a direct trip.
class TripRoute {
  const TripRoute({this.changes = const [], this.walkStart, this.walkEnd});

  final List<ConnectionLeg> changes;
  final TripWalk? walkStart;
  final TripWalk? walkEnd;

  bool get isDirect => changes.isEmpty && walkStart == null && walkEnd == null;
}

/// All departures from one station to another on one service date.
///
/// The JSON shape is the API's `/v2/timetable` answer,
/// with the date as a cache key and a `fetchedAt` added by the app.
class DayTimetable {
  const DayTimetable({
    required this.originId,
    required this.destinationId,
    required this.date,
    required this.departures,
    required this.fetchedAt,
    this.durationMinutes,
    this.legs = 1,
    this.destinations = const [],
    this.connections = const [],
    this.walkStart,
    this.walkEnd,
    this.route = RouteChoice.fastest,
    this.otherRoute = false,
    this.feedDate,
  });

  final int originId;
  final int destinationId;

  /// Service date (time part is zero).
  final DateTime date;

  /// Departures of the first train, sorted. They belong to [date], including the night
  /// service after midnight that the API lists as "00:xx". With [walkStart] they are the
  /// times at [TripWalk.stationName], not at the origin.
  final List<Departure> departures;
  final DateTime fetchedAt;

  /// Whole trip, walks included.
  final int? durationMinutes;

  /// Number of trains, 1 to 4. [departures] are those of the first one.
  final int legs;

  /// Final destinations of the first trains.
  final List<String> destinations;

  /// Every change in order, `legs - 1` of them; empty for a direct trip.
  final List<ConnectionLeg> connections;

  /// A walk before the first train or after the last one.
  final TripWalk? walkStart;
  final TripWalk? walkEnd;

  /// The route the API answered with.
  final RouteChoice route;

  /// The other [RouteChoice] gives another route for this pair and date.
  final bool otherRoute;

  /// Date of the GTFS feed the API used, "2026-11-24". Null in old entries.
  final String? feedDate;

  /// The first change, if any.
  ConnectionLeg? get connection => connections.isEmpty ? null : connections.first;

  TripRoute get tripRoute => TripRoute(changes: connections, walkStart: walkStart, walkEnd: walkEnd);

  /// False when a change lacks data: a cached copy is downloaded again. Entries cached
  /// before the API sent every change have only the first one.
  bool get complete => connections.length == legs - 1 && connections.every((c) => c.rideMinutes != null);

  factory DayTimetable.fromJson(Map<String, dynamic> json) {
    final day = parseDateKey(json['date'] as String);
    final all = json['connections'] as List?;
    final first = json['connection'] as Map?;
    return DayTimetable(
      originId: json['originId'] as int,
      destinationId: json['destinationId'] as int,
      date: day,
      departures: _departures(json['departures'], day),
      fetchedAt: DateTime.parse(json['fetchedAt'] as String),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
      legs: (json['legs'] as num?)?.toInt() ?? 1,
      destinations: ((json['destinations'] as List?) ?? const []).cast<String>(),
      connections: all != null
          ? all.map((c) => ConnectionLeg.fromJson(c as Map, day)).toList()
          : [if (first != null) ConnectionLeg.fromJson(first, day)],
      walkStart: TripWalk.fromJson(json['walkStart']),
      walkEnd: TripWalk.fromJson(json['walkEnd']),
      route: RouteChoice.parse(json['route']),
      otherRoute: json['otherRoute'] == true,
      feedDate: json['feedDate'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'originId': originId,
        'destinationId': destinationId,
        'date': formatDateKey(date),
        'departures': departures.map((d) => d.toJson()).toList(),
        'fetchedAt': fetchedAt.toIso8601String(),
        'durationMinutes': durationMinutes,
        'legs': legs,
        'destinations': destinations,
        'connections': connections.map((c) => c.toJson()).toList(),
        'walkStart': walkStart?.toJson(),
        'walkEnd': walkEnd?.toJson(),
        'route': route.name,
        'otherRoute': otherRoute,
        'feedDate': feedDate,
      };

  static List<Departure> _departures(Object? list, DateTime day) =>
      ((list as List?) ?? const []).map((d) => Departure.fromJson(Map<String, dynamic>.from(d as Map), day)).toList()
        ..sort(Departure.compare);
}
