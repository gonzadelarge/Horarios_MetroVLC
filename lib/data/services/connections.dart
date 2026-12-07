import '../models/day_timetable.dart';
import '../models/departure.dart';

/// Time to get off one train and reach the other platform. FGV uses 2 min after each
/// train's own arrival; the app adds it to the
/// usual ride, so it matches FGV's connection in most cases.
const transferMargin = Duration(minutes: 2);

/// For each departure of the first train, the train to take at each change, in order.
/// The list stops at the first change with no train left or no ride time, so it can be
/// shorter than the trip's changes. Direct trips give no entry.
///
/// After a train with a usual ride of N min, the next one is the first at or after
/// departure + N min + [transferMargin]; on a change through a tunnel, + the walk instead
/// of [transferMargin], as the API does.
///
/// Pass today and tomorrow: a connection can be after midnight. Each departure follows
/// the changes of the day it belongs to.
Map<Departure, List<Departure>> findConnections(List<Departure> departures, List<DayTimetable?> days) {
  final owners = [for (final day in days) day?.departures.toSet() ?? const <Departure>{}];
  final fallback = days.indexWhere((d) => d != null && d.connections.isNotEmpty);
  final pools = <(int, int), List<Departure>>{};

  // Trains of change [leg] on day [from] and the days after it that change at the same station.
  List<Departure> pool(int from, int leg) => pools.putIfAbsent((from, leg), () {
        final station = days[from]!.connections[leg].stationId;
        return <Departure>{
          for (final day in days.skip(from))
            if (day != null && day.connections.length > leg && day.connections[leg].stationId == station)
              ...day.connections[leg].departures,
        }.toList()
          ..sort(Departure.compare);
      });

  final chosen = <Departure, List<Departure>>{};
  for (final departure in departures) {
    var home = owners.indexWhere((o) => o.contains(departure));
    if (home == -1 || days[home]!.connections.isEmpty) home = fallback;
    if (home == -1) continue;

    final changes = days[home]!.connections;
    final chain = <Departure>[];
    var at = departure.at;
    for (final (leg, change) in changes.indexed) {
      final ride = change.rideMinutes;
      if (ride == null) break;
      final margin = change.isWalk ? Duration(minutes: change.walkMinutes!) : transferMargin;
      final earliest = at.add(Duration(minutes: ride) + margin);
      final next = pool(home, leg).where((t) => !t.at.isBefore(earliest)).firstOrNull;
      if (next == null) break;
      chain.add(next);
      at = next.at;
    }
    if (chain.isNotEmpty) chosen[departure] = chain;
  }
  return chosen;
}
