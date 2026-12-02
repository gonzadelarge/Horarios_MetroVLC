import 'package:horarios_metro_vlc/app/theme/app_theme.dart';
import 'package:horarios_metro_vlc/data/models/day_timetable.dart';
import 'package:horarios_metro_vlc/data/models/departure.dart';
import 'package:horarios_metro_vlc/data/services/connections.dart';
import 'package:horarios_metro_vlc/modules/home/widgets/departures.dart';
import 'package:horarios_metro_vlc/shared/connection_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
        connection: ConnectionLeg(
          stationId: 25,
          stationName: 'Àngel Guimerà',
          rideMinutes: ride,
          departures: times.map(l9).toList(),
          destinations: const ['Riba-roja de Túria'],
        ),
      );

  group('findConnections', () {
    final days = [
      day(date, [at(8, 28), at(9, 8), at(22, 28)]),
      day(DateTime(2026, 11, 3), [at(1, 8, 3)]),
    ];

    DateTime? connect(DateTime t, [List<DayTimetable?>? on]) => findConnections([l1(t)], on ?? days)[l1(t)]?.at;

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
      final train = findConnections([l1(at(8, 15))], days)[l1(at(8, 15))]!;
      expect(train.lineName, 'L9');
      expect(train.destination, 'Riba-roja de Túria');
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
          connections: {for (final t in next) t: long},
          transferAt: 'Àngel Guimerà',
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
        body: Departures(next: next, now: at(8, 0, 1), connections: {for (final t in next) t: long}),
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
        connections: {next[0]: l9(at(8, 28)), next[1]: l9(at(9, 8))},
        transferAt: 'Àngel Guimerà',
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
    await pump(tester, Departures(next: [l1(at(8, 15))], now: at(8, 0), transferAt: 'Àngel Guimerà'));

    expect(tester.takeException(), isNull);
    expect(find.text('Transbordo en Àngel Guimerà'), findsOneWidget);
    expect(find.textContaining('L9', findRichText: true), findsNothing);
  });

  testWidgets('a direct trip shows no change', (tester) async {
    await pump(tester, Departures(next: [at(8, 15), at(8, 45)].map(l1).toList(), now: at(8, 0)));

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Transbordo'), findsNothing);
    expect(find.byIcon(transferIcon), findsNothing);
    expect(find.text('L1'), findsNWidgets(2));
  });
}
