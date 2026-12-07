import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../core/clock.dart';
import '../../data/models/day_timetable.dart';
import '../../data/models/departure.dart';
import '../../data/models/favorite_trip.dart';
import '../../data/repositories/favorites_repository.dart';
import '../../data/repositories/timetable_repository.dart';
import '../../data/services/connections.dart';
import '../../shared/messages.dart';
import '../../shared/timetable_notice.dart';
import '../../l10n/l10n.dart';

class DayViewController extends GetxController {
  DayViewController(TripDirection initial, this._timetables, this._favorites, this._clock)
      : direction = initial.obs;

  /// Height of a closed row, so the list can jump straight to the next train.
  static const rowExtent = 60.0;

  /// Height of one step of an open row's trip.
  static const stepExtent = 24.0;

  /// How far ahead the date picker goes.
  static const maxDaysAhead = 60;

  final TimetableRepository _timetables;
  final FavoritesRepository _favorites;
  final Clock _clock;

  final Rx<TripDirection> direction;
  late final Rx<DateTime> date;

  /// The route asked for. Only [DayTimetable.otherRoute] makes the choice visible.
  final route = RouteChoice.fastest.obs;

  /// Rows opened to show every change of their trip, by index. Closed on every load.
  final open = <int>{}.obs;

  void toggleOpen(int index) => open.contains(index) ? open.remove(index) : open.add(index);
  final timetable = Rxn<DayTimetable>();

  /// The day after [date]: a late first train can connect after midnight.
  final nextDay = Rxn<DayTimetable>();
  final loading = false.obs;
  final failed = false.obs;

  /// The API has no timetable for this trip or day.
  final notice = Rxn<TimetableNotice>();
  final saved = false.obs;
  late final Rx<DateTime> now;
  final scroll = ScrollController();

  Timer? _ticker;
  int _requestId = 0;

  DateTime get today => _clock.today();
  DateTime get tomorrow => DateTime(today.year, today.month, today.day + 1);
  DateTime get lastSelectableDay => DateTime(today.year, today.month, today.day + maxDaysAhead);
  bool get isToday => date.value == today;

  /// Index of the next train, or -1 when all trains of the shown day have left.
  int get nextIndex {
    final departures = timetable.value?.departures ?? const [];
    final n = now.value;
    final from = DateTime(n.year, n.month, n.day, n.hour, n.minute);
    return departures.indexWhere((d) => !d.at.isBefore(from));
  }

  /// The trains to take at each change, for each departure.
  Map<Departure, List<Departure>> get connections {
    final departures = timetable.value?.departures ?? const <Departure>[];
    return findConnections(departures, [timetable.value, nextDay.value]);
  }

  FavoriteTrip get _trip {
    final d = direction.value;
    return FavoriteTrip(aId: d.originId, aName: d.originName, bId: d.destinationId, bName: d.destinationName);
  }

  @override
  void onInit() {
    super.onInit();
    now = _clock.now().obs;
    date = today.obs;
    _ticker = Timer.periodic(const Duration(seconds: 20), (_) => now.value = _clock.now());
    _updateSaved();
    load();
  }

  @override
  void onClose() {
    _ticker?.cancel();
    scroll.dispose();
    super.onClose();
  }

  void selectDate(DateTime day) {
    final d = dateOnly(day);
    if (d == date.value) return;
    date.value = d;
    load();
  }

  void selectRoute(RouteChoice choice) {
    if (choice == route.value) return;
    route.value = choice;
    load();
  }

  void swap() {
    direction.value = direction.value.reversed;
    load();
  }

  /// Saves the trip to the home screen, or removes it if it is already there.
  Future<void> toggleSaved() async {
    final trip = _trip;
    if (_favorites.contains(trip.id)) {
      await _favorites.remove(trip.id);
      showMessage(l10n.tripRemovedFromHome);
    } else {
      await _favorites.add(trip);
      showMessage(l10n.tripSavedToHome);
    }
    _updateSaved();
  }

  Future<void> load({bool force = false}) async {
    final request = ++_requestId;
    final d = direction.value;
    final day = date.value;
    final choice = route.value;
    final following = DateTime(day.year, day.month, day.day + 1);
    open.clear();
    timetable.value = _timetables.cached(d.originId, d.destinationId, day, route: choice);
    nextDay.value = _timetables.cached(d.originId, d.destinationId, following, route: choice);
    final hadCache = timetable.value != null;
    failed.value = false;
    notice.value = null;
    loading.value = true;
    if (hadCache && !force) _scrollToNext();

    try {
      final result = await _timetables.get(d.originId, d.destinationId, day, route: choice, force: force);
      if (request != _requestId) return;
      timetable.value = result;
      // Do not move the list again if the user is already looking at it.
      if (!hadCache) _scrollToNext();
      if (result.connections.isNotEmpty) {
        final next = await _timetables.get(d.originId, d.destinationId, following, route: choice, force: force);
        if (request == _requestId) nextDay.value = next;
      }
    } catch (e) {
      if (request != _requestId) return;
      if (timetable.value == null) {
        notice.value = TimetableNotice.of(e);
        failed.value = notice.value == null;
      }
    } finally {
      if (request == _requestId) loading.value = false;
    }
  }

  void _updateSaved() => saved.value = _favorites.contains(_trip.id);

  void _scrollToNext() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scroll.hasClients) return;
      final index = isToday ? max(nextIndex, 0) : 0;
      // Keep two past trains visible above the next one.
      final target = max(0, index - 2) * rowExtent;
      scroll.jumpTo(min(target, scroll.position.maxScrollExtent));
    });
  }
}
