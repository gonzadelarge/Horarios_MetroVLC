import 'package:get/get.dart';

import '../../core/clock.dart';
import '../../core/geo.dart';
import '../../data/models/day_timetable.dart';
import '../../data/models/favorite_trip.dart';
import '../../data/models/departure.dart';
import '../../data/models/station.dart';
import '../../data/repositories/favorite_stations_repository.dart';
import '../../data/repositories/home_station_repository.dart';
import '../../data/repositories/station_repository.dart';
import '../../data/repositories/timetable_repository.dart';
import '../../data/services/connections.dart';
import '../../data/services/location_service.dart';
import '../../data/services/nearby_stations.dart';
import '../../data/services/next_departures.dart';
import '../../data/storage/local_store.dart';
import '../../shared/messages.dart';
import '../../shared/pick_station.dart';
import '../../shared/timetable_notice.dart';
import '../../l10n/l10n.dart';

/// "Llévame a casa" and favourite stations: trains from the station nearest to
/// the user to a chosen destination.
class GoToController extends GetxController {
  GoToController(
    this._home,
    this._favorites,
    this._stations,
    this._timetables,
    this._location,
    this._store,
    this._clock,
  );

  static const preciseFixTimeout = Duration(seconds: 10);
  static const _precisePromptKey = 'precise_prompt';

  final HomeStationRepository _home;
  final FavoriteStationsRepository _favorites;
  final StationRepository _stations;
  final TimetableRepository _timetables;
  final LocationService _location;
  final LocalStore _store;
  final Clock _clock;

  /// Destination being searched, to show progress on its button.
  final searchingFor = Rxn<int>();

  /// True while the favourite stations are shown above the button.
  final favoritesOpen = false.obs;

  /// The direction shown in the sheet and its data.
  final direction = Rxn<TripDirection>();
  final today = Rxn<DayTimetable>();
  final tomorrow = Rxn<DayTimetable>();
  final loading = false.obs;
  final failed = false.obs;

  /// The API has no timetable for this trip or day.
  final notice = Rxn<TimetableNotice>();

  int _requestId = 0;
  Station? _destination;

  Station? get homeStation => _home.station.value;
  List<Station> get favorites => _favorites.stations;
  bool get canAddFavorite => favorites.length < FavoriteStationsRepository.maxStations;

  /// True when the sheet shows the trip to casa.
  bool get goingHome => direction.value?.destinationId == homeStation?.id;

  List<Departure> next(DateTime now) => nextDepartures([today.value, tomorrow.value], now);

  /// The trains to take at each change, for trips with more than one train.
  Map<Departure, List<Departure>> connections(List<Departure> departures) =>
      findConnections(departures, [today.value, tomorrow.value]);

  /// The changes and walks of the trip. Null before any timetable is loaded.
  TripRoute? get route => (today.value ?? tomorrow.value)?.tripRoute;

  /// Minutes of the trip, as in the day view. Null when unknown.
  int? get durationMinutes => (today.value ?? tomorrow.value)?.durationMinutes;

  Future<void> changeHome() async {
    final station = await pickStation(title: l10n.pickHomeTitle, subtitle: l10n.pickHomeSubtitle);
    if (station == null) return;
    await _home.set(station);
    showMessage(l10n.homeSet(station.name));
  }

  Future<void> addFavorite() async {
    final station = await pickStation(title: l10n.addFavoriteTitle);
    if (station == null) return;
    if (!await _favorites.add(station)) showMessage(l10n.favoriteAlreadySaved);
  }

  Future<void> removeFavorite(Station station) => _favorites.remove(station.id);

  /// Lets the user leave from any station. The open sheet updates itself.
  Future<void> changeOrigin() async {
    final d = direction.value;
    final destination = _destination;
    if (d == null || destination == null) return;
    final station = await pickStation(
      title: l10n.pickOriginTitle,
      subtitle: l10n.towardsStation(d.destinationName),
      excludeId: d.destinationId,
    );
    if (station != null) await load(station, destination);
  }

  /// [findOrigins] for casa, which is asked for first if it is not set.
  Future<List<NearbyStation>?> findOriginsHome() async {
    if (homeStation == null) await changeHome();
    final home = homeStation;
    return home == null ? null : findOrigins(home);
  }

  /// Stations to leave from to reach [destination], nearest first. Null when
  /// there is nothing to show: the user was already told why.
  Future<List<NearbyStation>?> findOrigins(Station destination) async {
    if (searchingFor.value != null) return null;
    final isHome = destination.id == homeStation?.id;

    searchingFor.value = destination.id;
    try {
      final here = await _position();
      if (here == null) return null;

      final List<Station> stations;
      try {
        stations = await _stations.getStations();
      } catch (_) {
        showMessage(l10n.stopsFailed);
        return null;
      }
      final nearby = nearbyStations(here, stations);
      if (nearby.isEmpty) {
        showMessage(l10n.stopsFailed);
        return null;
      }
      if (nearby.first.station.id == destination.id) {
        showMessage(isHome ? l10n.alreadyAtHome : l10n.alreadyAt(destination.name));
        return null;
      }
      return nearby.where((s) => s.station.id != destination.id).toList();
    } finally {
      searchingFor.value = null;
    }
  }

  /// Loads the trains from [origin] to [destination]. Cached data appears at once.
  Future<void> load(Station origin, Station destination) async {
    _destination = destination;
    final request = ++_requestId;
    final d = TripDirection(
      originId: origin.id,
      originName: origin.name,
      destinationId: destination.id,
      destinationName: destination.name,
    );
    final day = _clock.today();
    final nextDay = DateTime(day.year, day.month, day.day + 1);

    direction.value = d;
    today.value = _timetables.cached(d.originId, d.destinationId, day);
    tomorrow.value = _timetables.cached(d.originId, d.destinationId, nextDay);
    failed.value = false;
    notice.value = null;
    loading.value = true;

    var ok = true;
    final notices = <TimetableNotice?>[null, null];
    Future<DayTimetable?> fetch(int i, DateTime date, DayTimetable? fallback) async {
      try {
        return await _timetables.get(d.originId, d.destinationId, date);
      } catch (e) {
        notices[i] = TimetableNotice.of(e);
        if (notices[i] == null) ok = false;
        return fallback;
      }
    }

    final days = await Future.wait([fetch(0, day, today.value), fetch(1, nextDay, tomorrow.value)]);
    if (request != _requestId) return;
    today.value = days[0];
    tomorrow.value = days[1];
    failed.value = !ok && days[0] == null && days[1] == null;
    // With data, an empty list means "no more trains today", not a missing timetable.
    notice.value = days[0] == null && days[1] == null ? notices[0] ?? notices[1] : null;
    loading.value = false;
  }

  Future<GeoPoint?> _position() async {
    var access = await _location.access();
    if (access == LocationAccess.notAsked) {
      access = await _location.request() ? LocationAccess.granted : LocationAccess.denied;
    }
    if (access == LocationAccess.serviceOff) {
      showMessage(l10n.turnOnLocation);
      return null;
    }
    if (access != LocationAccess.granted) {
      showMessage(l10n.allowLocation);
      return null;
    }
    // The phone may have given approximate access before. Ask for more only
    // once: the button also works with approximate.
    if (_store.read<bool>(_precisePromptKey) != true) {
      await _store.write(_precisePromptKey, true);
      await _location.upgradeToPrecise();
    }
    final here = await quickPosition(_location, timeout: preciseFixTimeout);
    if (here == null) showMessage(l10n.locationFailed);
    return here;
  }
}
