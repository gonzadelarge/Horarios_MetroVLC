import 'package:horarios_metro_vlc/core/clock.dart';
import 'package:horarios_metro_vlc/data/api/metro_api.dart';
import 'package:horarios_metro_vlc/data/models/day_timetable.dart';
import 'package:horarios_metro_vlc/data/models/favorite_trip.dart';
import 'package:horarios_metro_vlc/data/repositories/favorites_repository.dart';
import 'package:horarios_metro_vlc/data/repositories/incident_repository.dart';
import 'package:horarios_metro_vlc/data/repositories/station_repository.dart';
import 'package:horarios_metro_vlc/data/repositories/timetable_repository.dart';
import 'package:horarios_metro_vlc/data/storage/local_store.dart';
import 'package:horarios_metro_vlc/data/storage/schema.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_api.dart';

void main() {
  late MemoryStore store;
  late FixedClock clock;
  late FakeApi fakeApi;

  MetroApi api({String url = FakeApi.url}) =>
      MetroApi(fakeApi.client, baseUrl: url, token: FakeApi.token, now: clock.now);

  setUp(() {
    store = MemoryStore();
    clock = FixedClock(DateTime(2026, 11, 26, 8));
    fakeApi = FakeApi();
  });

  group('TimetableRepository', () {
    final day = DateTime(2026, 11, 26);

    test('asks /v2/timetable with GTFS ids, the token and an ISO date', () async {
      final t = await TimetableRepository(api(), store, clock).get(120, 70, day);

      final request = fakeApi.requests.single;
      expect(request.url.toString(), 'https://api.example.com/v2/timetable?from=120&to=70&date=2026-11-26');
      expect(request.headers['Authorization'], 'Bearer secret');
      expect(t.departures, hasLength(130));
      expect(t.departures.first.lineName, 'L5');
      expect(t.fetchedAt, clock.now());
    });

    test('uses a fresh cache entry without a request', () async {
      final repo = TimetableRepository(api(), store, clock);
      await repo.get(120, 70, day);
      clock.value = clock.value.add(const Duration(hours: 11));
      await repo.get(120, 70, day);

      expect(fakeApi.requests, hasLength(1));
    });

    test('downloads again when the entry is old or forced', () async {
      final repo = TimetableRepository(api(), store, clock);
      await repo.get(120, 70, day);
      await repo.get(120, 70, day, force: true);
      clock.value = clock.value.add(const Duration(hours: 13));
      await repo.get(120, 70, day);

      expect(fakeApi.requests, hasLength(3));
    });

    test('throws when offline, and keeps the cache', () async {
      final repo = TimetableRepository(api(), store, clock);
      await repo.get(120, 70, day);
      fakeApi.down = true;

      await expectLater(
        repo.get(120, 70, day, force: true),
        throwsA(isA<MetroApiException>().having((e) => e.isNoTimetable, 'isNoTimetable', isFalse)),
      );
      expect(repo.cached(120, 70, day)?.departures, hasLength(130));
    });

    test('no_route and date_not_covered come out as such', () async {
      final repo = TimetableRepository(api(), store, clock);
      for (final code in [MetroApiException.noRoute, MetroApiException.dateNotCovered]) {
        fakeApi.timetableError = code;
        await expectLater(
          repo.get(120, 70, day),
          throwsA(isA<MetroApiException>()
              .having((e) => e.code, 'code', code)
              .having((e) => e.isNoTimetable, 'isNoTimetable', isTrue)),
        );
      }
      expect(repo.cached(120, 70, day), isNull);
    });

    test('without a URL every call fails', () async {
      await expectLater(TimetableRepository(api(url: ''), store, clock).get(120, 70, day), throwsA(isA<MetroApiException>()));
      expect(fakeApi.requests, isEmpty);
    });

    test('keeps the change of line with its ride time', () async {
      fakeApi.timetableFile = 'timetable_safranar_masia.json';
      final t = await TimetableRepository(api(), store, clock).get(21, 185, day);

      expect(t.legs, 2);
      expect(t.connection!.stationId, 25);
      expect(t.connection!.rideMinutes, 8);
      expect(t.complete, isTrue);
    });

    test('asks the fewest route only when chosen, and caches each route apart', () async {
      fakeApi
        ..timetableFile = 'timetable_benimaclet_cid_fastest.json'
        ..fewestFile = 'timetable_benimaclet_cid_fewest.json';
      final repo = TimetableRepository(api(), store, clock);
      final fastest = await repo.get(105, 73, day);
      final fewest = await repo.get(105, 73, day, route: RouteChoice.fewest);

      expect(fakeApi.requests.first.url.queryParameters.containsKey('route'), isFalse);
      expect(fakeApi.requests.last.url.queryParameters['route'], 'fewest');
      expect(fastest.legs, 3);
      expect(fewest.legs, 2);
      expect(repo.cached(105, 73, day)!.legs, 3);
      expect(repo.cached(105, 73, day, route: RouteChoice.fewest)!.legs, 2);

      await repo.get(105, 73, day, route: RouteChoice.fewest);
      expect(fakeApi.requests, hasLength(2));
    });

    test('drops entries in the key format without a route', () async {
      final repo = TimetableRepository(api(), store, clock);
      await store.write('tt:120:70:20261126', {'old': true});
      await repo.get(120, 70, day);
      await repo.prunePastDays();

      expect(store.keys.where((k) => k.startsWith('tt:')), ['tt:120:70:fastest:20261126']);
    });

    test('knows the newest feed date of its cache', () async {
      final repo = TimetableRepository(api(), store, clock);
      expect(repo.newestFeedDate(), isNull);
      await repo.get(120, 70, day);
      expect(repo.newestFeedDate(), '2026-11-24');
    });

    test('prunes past days only', () async {
      final repo = TimetableRepository(api(), store, clock);
      await repo.get(120, 70, DateTime(2026, 11, 25));
      await repo.get(120, 70, day);
      await repo.prunePastDays();

      expect(repo.cached(120, 70, DateTime(2026, 11, 25)), isNull);
      expect(repo.cached(120, 70, day), isNotNull);
    });
  });

  group('StationRepository', () {
    test('downloads, sorts and caches stations with their feed date', () async {
      final repo = StationRepository(api(), store, clock);
      final stations = await repo.getStations();

      expect(stations, hasLength(144));
      expect(stations.first.name, 'À Punt');
      final colon = stations.firstWhere((s) => s.name == 'Colón');
      expect(colon.id, 70);
      expect(colon.lines, [3, 5, 7, 9]);
      expect(repo.feedDate(), '2026-11-24');

      await repo.getStations();
      expect(fakeApi.requests, hasLength(1));
      expect(repo.cached(), hasLength(144));
    });

    test('"Àngel Guimerà" sorts with the A', () async {
      final names = (await StationRepository(api(), store, clock).getStations()).map((s) => s.name).toList();
      expect(names.indexOf('Àngel Guimerà'), lessThan(names.indexOf('Benimaclet')));
    });

    test('a list saved by another version of the app is downloaded again', () async {
      // 1.0.3 saved no version.
      for (final old in [null, '1.0.9']) {
        final repo = StationRepository(api(), store, clock);
        await repo.getStations(force: true);
        final entry = {...store.read<Map<String, dynamic>>('stations')!}..remove('appVersion');
        if (old != null) entry['appVersion'] = old;
        entry['items'] = [(entry['items'] as List).first];
        await store.write('stations', entry);

        fakeApi.down = true;
        expect(await repo.getStations(), hasLength(1), reason: 'offline, the old list stays');
        fakeApi.down = false;
        expect(await repo.getStations(), hasLength(144));
        final asked = fakeApi.requests.length;
        await repo.getStations();
        expect(fakeApi.requests, hasLength(asked), reason: 'only once');
      }
    });

    test('falls back to an old list when offline', () async {
      final repo = StationRepository(api(), store, clock);
      await repo.getStations();
      clock.value = clock.value.add(const Duration(days: 8));
      fakeApi.down = true;

      expect(await repo.getStations(), hasLength(144));
    });
  });

  group('IncidentRepository', () {
    test('downloads and caches the notices in the API order', () async {
      final repo = IncidentRepository(api(), store, clock);
      final answer = await repo.fetch();

      expect(answer.ok, isTrue);
      expect(answer.items.map((i) => i.priority), [true, false, false]);
      expect(answer.readAt, DateTime.utc(2026, 11, 25, 20, 47, 55).toLocal());

      final cached = repo.cached()!;
      expect(cached.fetchedAt, clock.now());
      expect(cached.answer.items, hasLength(3));
      expect(cached.answer.items.first.lines, [4]);
    });

    test('throws when offline', () async {
      fakeApi.down = true;
      await expectLater(IncidentRepository(api(), store, clock).fetch(), throwsA(isA<MetroApiException>()));
    });
  });

  group('FavoritesRepository', () {
    const trip = FavoriteTrip(aId: 120, aName: 'Aragó', bId: 70, bName: 'Colón');

    test('saves a trip once, in either direction', () async {
      final repo = FavoritesRepository(store);

      expect(await repo.add(trip), isTrue);
      expect(await repo.add(const FavoriteTrip(aId: 70, aName: 'Colón', bId: 120, bName: 'Aragó')), isFalse);
      expect(repo.all(), hasLength(1));
    });

    test('a trip gives both directions', () {
      expect(trip.directions.map((d) => d.key), ['120-70', '70-120']);
    });

    test('revision goes up on every change', () async {
      final repo = FavoritesRepository(store);
      await repo.add(trip);
      await repo.remove(trip.id);

      expect(repo.revision.value, 2);
      expect(repo.contains(trip.id), isFalse);
    });
  });

  group('migrateStore', () {
    test('erases a box without schema except the two prompt flags, once', () async {
      for (final key in [
        'favorites',
        'home_station',
        'favorite_stations',
        'learned_places',
        'stations',
        'lines',
        'tt:560:552:20261126',
        'incidents',
      ]) {
        await store.write(key, 'old');
      }
      await store.write('location_prompt', 'accepted');
      await store.write('precise_prompt', true);

      await migrateStore(store);
      expect(store.keys.toSet(), {'location_prompt', 'precise_prompt', 'schema'});
      expect(store.read<int>('schema'), storeSchema);
      expect(store.read<String>('location_prompt'), 'accepted');

      await store.write('favorites', const [
        {'aId': 120, 'aName': 'Aragó', 'bId': 70, 'bName': 'Colón'},
      ]);
      await migrateStore(store);
      expect(FavoritesRepository(store).all(), hasLength(1));
    });
  });
}
