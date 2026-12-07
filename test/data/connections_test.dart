import 'dart:convert';

import 'package:horarios_metro_vlc/app/theme/app_theme.dart';
import 'package:horarios_metro_vlc/data/models/day_timetable.dart';
import 'package:horarios_metro_vlc/data/models/departure.dart';
import 'package:horarios_metro_vlc/data/services/connections.dart';
import 'package:horarios_metro_vlc/modules/home/widgets/departures.dart';
import 'package:horarios_metro_vlc/shared/connection_label.dart';
import 'package:horarios_metro_vlc/core/time_format.dart';
import 'package:horarios_metro_vlc/shared/route_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

void main() {
  final date = DateTime(2026, 11, 2);
  DateTime at(int h, int m, [int day = 2]) => DateTime(2026, 11, day, h, m);
  Departure l1(DateTime t) => Departure(at: t, line: 1, destination: 'Seminari - CEU');
  Departure l9(DateTime t) => Departure(at: t, line: 9, destination: 'Riba-roja de Túria');

  DayTimetable day(DateTime date, List<DateTime> times, {int? ride = 8}) => DayTimetable(
        originId: 21,
        destinationId: 185,
        date: date,
        departures: const [],
        fetchedAt: date,
        legs: 2,
        connections: [
          ConnectionLeg(
            stationId: 25,
            stationName: 'Àngel Guimerà',
            rideMinutes: ride,
            departures: times.map(l9).toList(),
            destinations: const ['Riba-roja de Túria'],
          ),
        ],
      );

  const guimera = ConnectionLeg(
    stationId: 25,
    stationName: 'Àngel Guimerà',
    rideMinutes: 8,
    departures: [],
    destinations: [],
  );
  const route = TripRoute(changes: [guimera]);

  group('findConnections', () {
    final days = [
      day(date, [at(8, 28), at(9, 8), at(22, 28)]),
      day(DateTime(2026, 11, 3), [at(1, 8, 3)]),
    ];

    DateTime? connect(DateTime t, [List<DayTimetable?>? on]) => findConnections([l1(t)], on ?? days)[l1(t)]?.single.at;

    test('takes the first train reachable after the ride and the change', () {
      // 08:15 + 8 min + 2 min = 08:25.
      expect(connect(at(8, 15)), at(8, 28));
    });

    test('the limit is inclusive and one minute later is missed', () {
      expect(connect(at(8, 18)), at(8, 28));
      expect(connect(at(8, 19)), at(9, 8));
    });

    test('continues after midnight', () {
      expect(connect(at(22, 25)), at(1, 8, 3));
    });

    test('nothing without a later train or a ride time', () {
      expect(connect(at(8, 15), [day(date, [at(8, 0)])]), isNull);
      expect(connect(at(8, 15), [day(date, [at(9, 0)], ride: null)]), isNull);
      expect(connect(at(8, 15), [null]), isNull);
    });

    test('the connection carries its own line and destination', () {
      final train = findConnections([l1(at(8, 15))], days)[l1(at(8, 15))]!.single;
      expect(train.lineName, 'L9');
      expect(train.destination, 'Riba-roja de Túria');
    });
  });

  group('findConnections on real answers (2026-12-09)', () {
    DayTimetable parse(String file, [String date = '20261209']) {
      final json = jsonDecode(fixture(file)) as Map<String, dynamic>;
      return DayTimetable.fromJson({...json, 'date': date, 'fetchedAt': '2026-12-09T07:00:00.000'});
    }

    String chain(DayTimetable t, int h, int m) {
      final first = t.departures.firstWhere((d) => !d.at.isBefore(DateTime(2026, 12, 9, h, m)));
      final trains = findConnections([first], [t])[first] ?? const [];
      return [first, ...trains].map((d) => '${formatTime(d.at)} ${d.lineName}').join(', ');
    }

    test('three trains: Benimaclet -> Av. del Cid, fastest and fewest', () {
      expect(chain(parse('timetable_benimaclet_cid_fastest.json'), 8, 0), '08:07 L4, 08:13 L1, 08:25 L9');
      expect(chain(parse('timetable_benimaclet_cid_fewest.json'), 8, 0), '08:07 L4, 08:39 L3');
    });

    test('four trains with a walk: the walk replaces the 2 min margin', () {
      final t = parse('timetable_terramelar_oceanografic.json');
      // 08:31 L3 + 2 min to Xàtiva + 5 min on foot = 08:38 at Alacant.
      expect(chain(t, 8, 4), '08:04 L4, 08:21 L2, 08:31 L3, 08:51 L10');
    });

    test('a train of the next day follows its own day', () {
      final today = parse('timetable_benimaclet_cid_fastest.json');
      final tomorrow = parse('timetable_benimaclet_cid_fastest.json', '20261210');
      final late = tomorrow.departures.firstWhere((d) => d.at.hour == 8);
      final trains = findConnections([late], [today, tomorrow])[late]!;
      expect(trains, hasLength(2));
      expect(trains.every((d) => d.at.day == 10), isTrue);
    });
  });

  testWidgets('long names fit on a narrow phone and each train shows its connection', (tester) async {
    final long = Departure(at: at(8, 28), line: 9, destination: 'Riba-roja de Túria, Alboraia Peris Aragó');
    final next = [at(8, 15), at(8, 25), at(8, 45)].map(l1).toList();
    // The test font is about twice as wide as a real one, so this is narrow.
    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Departures(
          next: next,
          now: at(8, 0),
          connections: {for (final t in next) t: [long]},
          route: route,
        ),
      ),
    ));

    expect(tester.takeException(), isNull);
    expect(find.textContaining('08:28', findRichText: true), findsNWidgets(3));
    expect(find.text('L1'), findsNWidgets(3));
    expect(find.text('Transbordo en Àngel Guimerà'), findsOneWidget);

    // Tomorrow's first train: the "mañana" tag takes the room beside the time.
    tester.view.physicalSize = const Size(600, 600);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Departures(next: next, now: at(8, 0, 1), connections: {for (final t in next) t: [long]}),
      ),
    ));

    expect(tester.takeException(), isNull);
    expect(find.textContaining('08:28', findRichText: true), findsNWidgets(3));
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: Scaffold(body: child)));
  }

  testWidgets('the first train reads top down: train, change station, next train', (tester) async {
    final next = [at(8, 15), at(8, 45)].map(l1).toList();
    await pump(
      tester,
      Departures(
        next: next,
        now: at(8, 0),
        connections: {
          next[0]: [l9(at(8, 28))],
          next[1]: [l9(at(9, 8))],
        },
        route: route,
      ),
    );

    expect(tester.takeException(), isNull);
    final train = tester.getTopLeft(find.text('L1').first);
    final station = tester.getTopLeft(find.text('Transbordo en Àngel Guimerà'));
    final connection = tester.getTopLeft(find.textContaining('08:28', findRichText: true).first);
    expect(train.dy, lessThan(station.dy));
    expect(station.dy, lessThan(connection.dy));
    // The later train has its own connection, under its label.
    final laterTrain = tester.getTopLeft(find.text('L1').last);
    final laterConnection = tester.getTopLeft(find.textContaining('09:08', findRichText: true).first);
    expect(laterConnection.dy, greaterThan(laterTrain.dy));
    expect(laterConnection.dx, laterTrain.dx);
    // One change icon in the steps, one before the later connection.
    expect(find.byIcon(transferIcon), findsNWidgets(2));
  });

  testWidgets('the change station shows even without a known connection', (tester) async {
    await pump(tester, Departures(next: [l1(at(8, 15))], now: at(8, 0), route: route));

    expect(tester.takeException(), isNull);
    expect(find.text('Transbordo en Àngel Guimerà'), findsOneWidget);
    expect(find.textContaining('L9', findRichText: true), findsNothing);
  });

  testWidgets('every change and walk shows as a step, in trip order', (tester) async {
    const xativa = TripWalk(stationId: 71, stationName: 'Xàtiva', minutes: 5);
    const alacant = ConnectionLeg(
      stationId: 190,
      stationName: 'Alacant',
      rideMinutes: 2,
      departures: [],
      destinations: [],
      walkFromId: 71,
      walkFromName: 'Xàtiva',
      walkMinutes: 5,
    );
    final next = [l1(at(8, 15)), l1(at(8, 45))];
    await pump(
      tester,
      Departures(
        next: next,
        now: at(8, 0),
        route: const TripRoute(changes: [guimera, alacant], walkStart: xativa),
        connections: {
          next[0]: [l9(at(8, 28)), Departure(at: at(8, 41), line: 10, destination: 'Natzaret')],
          next[1]: [l9(at(9, 8)), Departure(at: at(9, 21), line: 10, destination: 'Natzaret')],
        },
      ),
    );

    expect(tester.takeException(), isNull);
    double y(Finder f) => tester.getTopLeft(f).dy;
    final walk = find.text('Ve a pie hasta Xàtiva, 5 min', findRichText: true);
    final change = find.text('Transbordo en Àngel Guimerà', findRichText: true);
    final onFoot = find.text('Baja en Xàtiva y ve a pie a Alacant, 5 min', findRichText: true);
    expect(y(walk), lessThan(y(find.text('L1').first)));
    expect(y(find.text('L1').first), lessThan(y(change)));
    expect(y(change), lessThan(y(find.textContaining('08:28', findRichText: true).first)));
    expect(y(onFoot), lessThan(y(find.textContaining('08:41', findRichText: true).first)));
    // The later train lists both connections, the second after the walk icon.
    expect(y(find.textContaining('09:08', findRichText: true)), lessThan(y(find.textContaining('09:21', findRichText: true))));
    expect(find.byIcon(walkIcon), findsNWidgets(3));
  });

  testWidgets('a direct trip shows no change', (tester) async {
    await pump(tester, Departures(next: [at(8, 15), at(8, 45)].map(l1).toList(), now: at(8, 0)));

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Transbordo'), findsNothing);
    expect(find.byIcon(transferIcon), findsNothing);
    expect(find.text('L1'), findsNWidgets(2));
  });
}
