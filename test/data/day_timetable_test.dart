import 'dart:convert';

import 'package:horarios_metro_vlc/data/models/day_timetable.dart';
import 'package:horarios_metro_vlc/data/models/departure.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

void main() {
  final fetchedAt = DateTime(2026, 11, 25, 9);

  // Real answers of /v2/timetable for 2026-11-26.
  DayTimetable parse(String file) {
    final json = jsonDecode(fixture(file)) as Map<String, dynamic>;
    return DayTimetable.fromJson({...json, 'date': '20261126', 'fetchedAt': fetchedAt.toIso8601String()});
  }

  test('reads the real API answer with line and destination per train', () {
    final t = parse('timetable_arago_colon.json');

    expect(t.departures, hasLength(130));
    expect(t.departures.first, Departure(at: DateTime(2026, 11, 26, 5, 49), line: 5, destination: 'Aeroport'));
    expect(t.departures[1].lineName, 'L7');
    expect(t.departures[1].destination, 'Torrent Avinguda');
    expect(t.departures.last.at, DateTime(2026, 11, 26, 22, 49));
    expect(t.durationMinutes, 5);
    expect(t.legs, 1);
    expect(t.destinations, ['Aeroport', 'Av. del Cid', 'Torrent Avinguda']);
    expect(t.feedDate, '2026-11-24');
  });

  test('reads the second leg of a change of line', () {
    final t = parse('timetable_safranar_masia.json');

    expect(t.legs, 2);
    expect(t.connection!.stationId, 25);
    expect(t.connection!.stationName, 'Àngel Guimerà');
    expect(t.connection!.rideMinutes, 8);
    expect(
      t.connection!.departures.first,
      Departure(at: DateTime(2026, 11, 26, 5, 25), line: 9, destination: 'Riba-roja de Túria'),
    );
    expect(t.complete, isTrue);
  });

  test('survives a cache round trip', () {
    for (final file in ['timetable_arago_colon.json', 'timetable_safranar_masia.json']) {
      final original = parse(file);
      final copy = DayTimetable.fromJson(jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>);

      expect(copy.departures, original.departures);
      expect(copy.date, original.date);
      expect(copy.fetchedAt, original.fetchedAt);
      expect(copy.destinations, original.destinations);
      expect(copy.durationMinutes, original.durationMinutes);
      expect(copy.feedDate, original.feedDate);
      expect(copy.connection?.departures, original.connection?.departures);
      expect(copy.connection?.rideMinutes, original.connection?.rideMinutes);
    }
  });

  // Real answers of /v2/timetable for Wednesday 2026-12-09 (feed of 2026-12-01).
  DayTimetable parseDec(String file) {
    final json = jsonDecode(fixture(file)) as Map<String, dynamic>;
    return DayTimetable.fromJson({...json, 'date': '20261209', 'fetchedAt': fetchedAt.toIso8601String()});
  }

  test('reads every change of a three-train trip and the other route', () {
    final fastest = parseDec('timetable_benimaclet_cid_fastest.json');
    expect(fastest.legs, 3);
    expect(fastest.connections.map((c) => c.stationName), ['Empalme', 'Àngel Guimerà']);
    expect(fastest.connections.map((c) => c.rideMinutes), [3, 8]);
    expect(fastest.connection!.stationName, 'Empalme');
    expect(fastest.route, RouteChoice.fastest);
    expect(fastest.otherRoute, isTrue);
    expect(fastest.complete, isTrue);

    final fewest = parseDec('timetable_benimaclet_cid_fewest.json');
    expect(fewest.legs, 2);
    expect(fewest.connections.single.stationName, 'Benimaclet');
    expect(fewest.route, RouteChoice.fewest);
    expect(fewest.durationMinutes, greaterThan(fastest.durationMinutes!));
  });

  test('reads a walk at the start: the times are at the other station', () {
    final t = parseDec('timetable_alacant_colon.json');
    expect(t.legs, 1);
    expect(t.connections, isEmpty);
    expect(t.walkStart!.stationId, 71);
    expect(t.walkStart!.stationName, 'Xàtiva');
    expect(t.walkStart!.minutes, 5);
    expect(t.walkEnd, isNull);
    expect(t.tripRoute.isDirect, isFalse);
    expect(t.otherRoute, isFalse);
  });

  test('reads four trains with a change on foot', () {
    final t = parseDec('timetable_terramelar_oceanografic.json');
    expect(t.legs, 4);
    expect(t.connections, hasLength(3));
    expect(t.connections.take(2).any((c) => c.isWalk), isFalse);
    final walk = t.connections.last;
    expect(walk.isWalk, isTrue);
    expect(walk.walkFromId, 71);
    expect(walk.walkFromName, 'Xàtiva');
    expect(walk.stationName, 'Alacant');
    expect(walk.walkMinutes, 5);
    expect(t.complete, isTrue);
  });

  test('new answers survive a cache round trip', () {
    for (final file in [
      'timetable_benimaclet_cid_fewest.json',
      'timetable_alacant_colon.json',
      'timetable_terramelar_oceanografic.json',
    ]) {
      final original = parseDec(file);
      final copy = DayTimetable.fromJson(jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>);
      expect(copy.legs, original.legs);
      expect(copy.route, original.route);
      expect(copy.otherRoute, original.otherRoute);
      expect(copy.walkStart?.stationName, original.walkStart?.stationName);
      expect(copy.walkStart?.minutes, original.walkStart?.minutes);
      expect(copy.connections.map((c) => c.stationName), original.connections.map((c) => c.stationName));
      expect(copy.connections.map((c) => c.walkFromName), original.connections.map((c) => c.walkFromName));
      expect(copy.connections.map((c) => c.walkMinutes), original.connections.map((c) => c.walkMinutes));
      for (final (i, c) in copy.connections.indexed) {
        expect(c.departures, original.connections[i].departures);
      }
    }
  });

  test('an old cache entry with only the first of two changes is downloaded again', () {
    final json = jsonDecode(fixture('timetable_benimaclet_cid_fastest.json')) as Map<String, dynamic>;
    final first = (json['connections'] as List).first;
    final old = DayTimetable.fromJson({
      ...json..remove('connections'),
      'connection': first,
      'date': '20261209',
      'fetchedAt': fetchedAt.toIso8601String(),
    });
    expect(old.connections, hasLength(1));
    expect(old.complete, isFalse);
  });

  DayTimetable day(List<Map<String, dynamic>> departures) => DayTimetable.fromJson({
        'originId': 1,
        'destinationId': 2,
        'date': '20261031',
        'departures': departures,
        'fetchedAt': fetchedAt.toIso8601String(),
      });

  test('night service under hour 00 belongs to the same date and comes first', () {
    final t = day([
      {'time': '23:43', 'line': 5, 'destination': 'Aeroport'},
      {'time': '00:03', 'line': 5, 'destination': 'Aeroport'},
    ]);
    expect(t.departures.map((d) => d.at), [DateTime(2026, 10, 31, 0, 3), DateTime(2026, 10, 31, 23, 43)]);
  });

  test('a line that is not a number has no name', () {
    final t = day([
      {'time': '08:00', 'line': 0, 'destination': 'Aeroport'},
    ]);
    expect(t.departures.single.lineName, isEmpty);
  });
}
