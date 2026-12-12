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
import '../../shared/route_steps.dart';
import '../../shared/timetable_notice.dart';
import '../../l10n/l10n.dart';

/// One row of the day list: a train, the band where the next day starts, or a note.
class DayRow {
  const DayRow.train(this.index, Departure this.train, DayTimetable this.day)
      : divider = null,
        note = null;
  const DayRow.divider(DateTime this.divider)
      : index = -1,
        train = null,
        day = null,
        note = null;
  const DayRow.note(String this.note)
      : index = -1,
        train = null,
        day = null,
        divider = null;

  /// Position among the trains of the list, -1 for other rows.
  final int index;
  final Departure? train;

  /// The timetable the train belongs to: its route and changes.
  final DayTimetable? day;

  /// The date that starts below this band.
  final DateTime? divider;
  final String? note;
}

class DayViewController extends GetxController {
  DayViewController(TripDirection initial, this._timetables, this._favorites, this._clock)
      : direction = initial.obs;

  /// Height of a closed row, so the list can jump straight to the next train.
  static const rowExtent = 60.0;

  /// Height of one step of an open row's trip.
  static const stepExtent = 24.0;

  /// Height of a note row.
  static const dividerExtent = 44.0;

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

  /// Today and tomorrow are one list, with a band where tomorrow starts: a train at
  /// 00:08 is not hidden behind the "Mañana" button. The two buttons only scroll it.
  bool get twoDays => isToday;

  /// The day button that matches the part of the list on screen.
  final shownDay = Rx<DateTime>(DateTime(0));

  /// Every train of the list, in time order, with the timetable it comes from.
  List<(Departure, DayTimetable)> get trains {
    final first = timetable.value;
    if (first == null) return const [];
    final second = twoDays ? nextDay.value : null;
    final seen = <Departure>{};
    return [
      for (final day in [first, ?second])
        for (final train in day.departures)
          if (seen.add(train)) (train, day),
    ]..sort((a, b) => Departure.compare(a.$1, b.$1));
  }

  /// The list as shown: trains, and with [twoDays] the band where tomorrow starts.
  List<DayRow> get rows {
    final all = trains;
    final result = <DayRow>[];
    var divided = !twoDays;
    for (final (i, (train, day)) in all.indexed) {
      if (!divided && dateOnly(train.at).isAfter(date.value)) {
        result.add(DayRow.divider(tomorrow));
        divided = true;
      }
      result.add(DayRow.train(i, train, day));
    }
    if (!divided) {
      result.add(DayRow.divider(tomorrow));
      final next = nextDay.value;
      if (next != null && next.departures.isEmpty) result.add(DayRow.note(l10n.noTrainsThisDay));
      if (next == null && nextDayNotice.value != null) result.add(DayRow.note('${nextDayNotice.value!.text}.'));
    }
    return result;
  }

  /// Why tomorrow has no timetable, when the API says so.
  final nextDayNotice = Rxn<TimetableNotice>();

  /// Index of the next train among [trains], or -1 when all of them have left.
  int get nextIndex {
    final n = now.value;
    final from = DateTime(n.year, n.month, n.day, n.hour, n.minute);
    return trains.indexWhere((t) => !t.$1.at.isBefore(from));
  }

  /// The trains to take at each change, for each departure.
  Map<Departure, List<Departure>> get connections {
    final departures = [for (final (train, _) in trains) train];
    return findConnections(departures, [timetable.value, nextDay.value]);
  }

  /// Height of [row] in the list.
  double extentOf(DayRow row, Set<int> open, Map<Departure, List<Departure>> connections) {
    final train = row.train;
    if (train == null) return row.divider != null ? rowExtent : dividerExtent;
    if (!open.contains(row.index)) return rowExtent;
    final steps = RouteSteps.count(row.day!.tripRoute, (connections[train] ?? const []).length);
    return rowExtent + steps * stepExtent + 12;
  }

  /// Distance from the top of the list to the row at [rowIndex].
  double offsetOf(List<DayRow> list, int rowIndex) {
    final o = open.toSet();
    final c = connections;
    var offset = 0.0;
    for (final row in list.take(rowIndex)) {
      offset += extentOf(row, o, c);
    }
    return offset;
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
    shownDay.value = today;
    scroll.addListener(_followScroll);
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

  /// Hoy and Mañana scroll the two-day list; any other day loads that day alone.
  void selectDate(DateTime day) {
    final d = dateOnly(day);
    if (d == today || d == tomorrow) {
      shownDay.value = d;
      if (isToday) {
        _scrollTo(d, animate: true);
        return;
      }
      date.value = today;
      load(focus: d);
      return;
    }
    if (d == date.value) return;
    date.value = d;
    shownDay.value = d;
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

  /// [focus] is the day the list scrolls to once loaded: today's next train or the
  /// start of tomorrow.
  Future<void> load({bool force = false, DateTime? focus}) async {
    final request = ++_requestId;
    final target = focus ?? shownDay.value;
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
    nextDayNotice.value = null;
    loading.value = true;
    if (hadCache && !force) _scrollTo(target);

    try {
      final result = await _timetables.get(d.originId, d.destinationId, day, route: choice, force: force);
      if (request != _requestId) return;
      timetable.value = result;
      // Do not move the list again if the user is already looking at it.
      if (!hadCache && target == day) _scrollTo(target);
      // Tomorrow is part of the list from today, and a late train can connect after midnight.
      if (twoDays || result.connections.isNotEmpty) {
        try {
          final next = await _timetables.get(d.originId, d.destinationId, following, route: choice, force: force);
          if (request == _requestId) nextDay.value = next;
        } catch (e) {
          if (request == _requestId && nextDay.value == null) nextDayNotice.value = TimetableNotice.of(e);
        }
        if (request == _requestId && !hadCache && target != day) _scrollTo(target);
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

  /// Today: the next train, with two past trains above it. Tomorrow: its band at the top.
  void _scrollTo(DateTime day, {bool animate = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scroll.hasClients) return;
      final list = rows;
      double target;
      if (twoDays && day == tomorrow) {
        final band = list.indexWhere((r) => r.divider != null);
        target = band == -1 ? scroll.position.maxScrollExtent : offsetOf(list, band);
      } else {
        final next = isToday ? max(nextIndex, 0) : 0;
        final row = list.indexWhere((r) => r.index == max(0, next - 2));
        target = row == -1 ? 0 : offsetOf(list, row);
      }
      target = min(target, scroll.position.maxScrollExtent);
      _following = false;
      if (animate) {
        scroll
            .animateTo(target, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic)
            .whenComplete(() => _following = true);
      } else {
        scroll.jumpTo(target);
        _following = true;
      }
    });
  }

  /// False while the list moves to a day the user picked, so the buttons do not flicker.
  bool _following = true;

  /// Marks Mañana once its band is in the upper part of the screen, Hoy otherwise.
  void _followScroll() {
    if (!_following || !twoDays || !scroll.hasClients) return;
    final list = rows;
    final band = list.indexWhere((r) => r.divider != null);
    if (band == -1) return;
    final position = scroll.position;
    final atEnd = position.pixels >= position.maxScrollExtent - 1;
    final past = offsetOf(list, band) <= position.pixels + position.viewportDimension * 0.4;
    shownDay.value = past || (atEnd && shownDay.value == tomorrow) ? tomorrow : today;
  }
}
