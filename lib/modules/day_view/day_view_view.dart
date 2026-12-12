import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_theme.dart';
import '../../core/time_format.dart';
import '../../data/models/day_timetable.dart';
import '../../data/models/departure.dart';
import '../../shared/connection_label.dart';
import '../../shared/route_steps.dart';
import '../../shared/route_text.dart';
import '../../shared/train_label.dart';
import 'day_view_controller.dart';
import '../../l10n/l10n.dart';

class DayViewView extends GetView<DayViewController> {
  const DayViewView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.timetables),
        actions: [
          Obx(() {
            final tt = controller.timetable.value;
            final choice = controller.route.value;
            // Stays while "fewest" is picked, so the user can always go back.
            if (tt == null || (!tt.otherRoute && choice == RouteChoice.fastest)) return const SizedBox.shrink();
            return PopupMenuButton<RouteChoice>(
              tooltip: l10n.chooseRoute,
              initialValue: choice,
              onSelected: controller.selectRoute,
              icon: Icon(Icons.alt_route_rounded, color: choice == RouteChoice.fewest ? t.accent : null),
              itemBuilder: (context) => [
                for (final option in RouteChoice.values)
                  CheckedPopupMenuItem(value: option, checked: option == choice, child: Text(routeName(option))),
              ],
            );
          }),
          Obx(
            () => IconButton(
              onPressed: controller.toggleSaved,
              tooltip: controller.saved.value ? l10n.removeFromHome : l10n.saveToHome,
              icon: Icon(
                controller.saved.value ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                color: controller.saved.value ? t.accent : null,
              ),
            ),
          ),
          IconButton(onPressed: controller.swap, tooltip: l10n.reverse, icon: const Icon(Icons.swap_vert_rounded)),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(
            () => _Summary(
              origin: controller.direction.value.originName,
              destination: controller.direction.value.destinationName,
              timetable: controller.timetable.value,
              route: controller.route.value,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Obx(() {
              controller.now.value;
              final today = controller.today;
              final tomorrow = controller.tomorrow;
              final date = controller.date.value;
              final other = !controller.twoDays;
              final shown = controller.shownDay.value;
              return Row(
                children: [
                  Expanded(
                    child: SegmentedButton<DateTime>(
                      showSelectedIcon: false,
                      emptySelectionAllowed: true,
                      segments: [
                        ButtonSegment(value: today, label: Text(l10n.today)),
                        ButtonSegment(value: tomorrow, label: Text(l10n.tomorrow)),
                      ],
                      selected: other ? {} : {shown},
                      onSelectionChanged: (s) {
                        if (s.isNotEmpty) controller.selectDate(s.first);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  _DateButton(
                    label: other ? '${formatWeekdayShort(date)} ${date.day}/${date.month}' : l10n.otherDay,
                    selected: other,
                    onPressed: () => _pickDate(context),
                  ),
                ],
              );
            }),
          ),
          Divider(color: t.border),
          Expanded(child: Obx(() => _list(context, t))),
        ],
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: controller.date.value,
      firstDate: controller.today,
      lastDate: controller.lastSelectableDay,
      helpText: l10n.pickDay,
    );
    if (picked != null) controller.selectDate(picked);
  }

  Widget _list(BuildContext context, AppTokens t) {
    final timetable = controller.timetable.value;
    final now = controller.now.value;
    final isToday = controller.isToday;
    // Read these so Obx rebuilds when tomorrow arrives.
    controller.nextDay.value;
    controller.nextDayNotice.value;
    final nextIndex = isToday ? controller.nextIndex : 0;
    final connections = controller.connections;
    final open = controller.open.toSet();

    if (timetable == null) {
      final notice = controller.notice.value;
      if (notice != null) return _Message(text: '${notice.text}.');
      if (controller.failed.value) {
        return _Message(
          text: '${l10n.timetablesFailed}.',
          action: TextButton(onPressed: () => controller.load(force: true), child: Text(l10n.retry)),
        );
      }
      return const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)));
    }
    if (timetable.departures.isEmpty && !controller.twoDays) {
      return _Message(text: l10n.noTrainsThisDay);
    }
    final rows = controller.rows;

    return RefreshIndicator(
      onRefresh: () => controller.load(force: true),
      child: ListView.builder(
        controller: controller.scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        itemExtentBuilder: (i, _) => i < rows.length ? controller.extentOf(rows[i], open, connections) : null,
        padding: EdgeInsets.only(bottom: 32 + MediaQuery.paddingOf(context).bottom),
        itemCount: rows.length,
        itemBuilder: (context, r) {
          final row = rows[r];
          final train = row.train;
          if (row.divider != null) return _DayBand(day: row.divider!);
          if (train == null) return _Note(text: row.note!);
          final i = row.index;
          final route = row.day!.tripRoute;
          final past = isToday && (nextIndex == -1 || i < nextIndex);
          return _Row(
            train: train,
            connections: connections[train] ?? const [],
            route: route,
            open: open.contains(i),
            onTap: route.isDirect ? null : () => controller.toggleOpen(i),
            now: now,
            past: past,
            isNext: isToday && i == nextIndex,
            showUntil: isToday && !past && train.at.difference(now).inMinutes < 60,
          );
        },
      ),
    );
  }
}

/// The row where the next day starts in the two-day list: "Mañana · dom 13/12". As tall
/// as a train row and with the same bottom line, on a light grey background.
class _DayBand extends StatelessWidget {
  const _DayBand({required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    return Container(
      height: DayViewController.rowExtent,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: Color.lerp(t.background, t.border, 0.7),
        border: Border(bottom: BorderSide(color: t.border)),
      ),
      child: Row(
        children: [
          Icon(Icons.nights_stay_outlined, size: 16, color: t.muted),
          const SizedBox(width: 8),
          Text(
            '${l10n.tomorrow} · ${formatWeekdayShort(day)} ${day.day}/${day.month}',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.2, color: t.muted),
          ),
        ],
      ),
    );
  }
}

/// A short note in the list, such as "No hay trenes este día." under tomorrow's band.
class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    return Container(
      height: DayViewController.dividerExtent,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.centerLeft,
      child: Text(text, style: TextStyle(color: t.muted)),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({required this.label, required this.selected, required this.onPressed});

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(Icons.calendar_today_rounded, size: 16, color: selected ? t.background : t.muted),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 40),
        backgroundColor: selected ? t.text : t.surface,
        foregroundColor: selected ? t.background : t.muted,
        side: BorderSide(color: t.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.origin, required this.destination, required this.timetable, required this.route});

  final String origin;
  final String destination;
  final DayTimetable? timetable;

  /// The route asked for, named in the details when there is a choice.
  final RouteChoice route;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final tt = timetable;
    final details = <String>[
      if (tt != null && (tt.otherRoute || route == RouteChoice.fewest)) routeName(route),
      if (tt?.durationMinutes != null) l10n.tripMinutes(tt!.durationMinutes!),
      if (tt != null && tt.destinations.isNotEmpty) l10n.trainsTowards(tt.destinations.join(', ')),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            origin,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -0.4, color: t.text),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Icon(Icons.arrow_forward_rounded, size: 18, color: t.faint),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  destination,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: t.muted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(details.join(' · '), style: TextStyle(fontSize: 13, color: t.muted, height: 1.4)),
          ],
          if (tt != null && !tt.tripRoute.isDirect) ...[const SizedBox(height: 8), _RouteNote(timetable: tt)],
        ],
      ),
    );
  }
}

/// The walks and changes of the trip, one line each with its icon, in trip order.
/// "Transbordo en Àngel Guimerà" uses the change icon that also marks each row's
/// connection.
class _RouteNote extends StatelessWidget {
  const _RouteNote({required this.timetable});

  final DayTimetable timetable;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final strong = TextStyle(fontWeight: FontWeight.w600, color: t.text);
    final tt = timetable;
    final lines = <(IconData, List<InlineSpan>)>[
      if (tt.walkStart != null)
        (
          walkIcon,
          [...walkStartSpans(tt.walkStart!, strong), TextSpan(text: l10n.timesFromThere)],
        ),
      for (final change in tt.connections) (changeIcon(change), changeSpans(change, strong)),
      if (tt.connections.isEmpty && tt.legs > 1) (transferIcon, [TextSpan(text: l10n.withChange)]),
      if (tt.walkEnd != null) (walkIcon, walkEndSpans(tt.walkEnd!, strong)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (icon, spans) in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(icon, size: 16, color: t.muted),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text.rich(
                    TextSpan(children: spans),
                    style: TextStyle(fontSize: 13, height: 1.4, color: t.muted),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.train,
    this.connections = const [],
    this.route = const TripRoute(),
    this.open = false,
    this.onTap,
    required this.now,
    required this.past,
    required this.isNext,
    required this.showUntil,
  });

  final Departure train;

  /// The train to take at each change, as far as it is known.
  final List<Departure> connections;

  /// The trip's changes and walks.
  final TripRoute route;

  /// Show the whole trip under the row.
  final bool open;

  /// Opens or closes the row. Null for a direct trip.
  final VoidCallback? onTap;
  final DateTime now;
  final bool past;
  final bool isNext;
  final bool showUntil;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final color = past ? t.faint : (isNext ? t.accent : t.text);
    final header = SizedBox(
      height: DayViewController.rowExtent - 1,
      child: Row(
        children: [
          SizedBox(width: 14, child: isNext ? Icon(Icons.circle, size: 8, color: t.accent) : null),
          const SizedBox(width: 6),
          Text(
            formatTime(train.at),
            style: TextStyle(
              fontSize: 20,
              fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
              color: color,
              fontFeatures: tabular,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Opacity(
                opacity: past ? 0.6 : 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrainLabel(train: train, fontSize: 14),
                    if (connections.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      _ChainLabel(trains: connections, route: route),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (showUntil)
            Text(
              formatUntil(train.at, now),
              style: TextStyle(
                fontSize: 14,
                fontWeight: isNext ? FontWeight.w600 : FontWeight.w400,
                color: isNext ? t.accent : t.muted,
                fontFeatures: tabular,
              ),
            ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            Icon(open ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 20, color: t.faint),
          ],
        ],
      ),
    );
    return Material(
      color: isNext ? t.accentSoft : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: t.border)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                if (open)
                  Padding(
                    padding: const EdgeInsets.only(left: 20, bottom: 12),
                    child: Opacity(
                      opacity: past ? 0.6 : 1,
                      child: RouteSteps(
                        train: train,
                        route: route,
                        connections: connections,
                        showFirstTime: true,
                        stepHeight: DayViewController.stepExtent,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The trains after the first one on a single line: "08:13 L1 › 08:25 L9 Riba-roja de
/// Túria", after the icon of the first change. Cut at the end when it does not fit.
class _ChainLabel extends StatelessWidget {
  const _ChainLabel({required this.trains, required this.route});

  final List<Departure> trains;
  final TripRoute route;

  @override
  Widget build(BuildContext context) {
    if (trains.length == 1) {
      final icon = route.changes.isEmpty ? transferIcon : changeIcon(route.changes.first);
      return ConnectionLabel(connection: trains.single, icon: icon);
    }
    final t = AppTokens.of(context);
    final strong = TextStyle(fontWeight: FontWeight.w700, color: t.text);
    final walk = route.changes.any((c) => c.isWalk);
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(transferIcon, size: 16, color: t.muted),
            ),
          ),
          for (final (i, train) in trains.indexed) ...[
            if (i > 0) const TextSpan(text: '  ›  '),
            TextSpan(
              text: formatTime(train.at),
              style: strong.copyWith(fontFeatures: tabular),
            ),
            if (train.lineName.isNotEmpty) TextSpan(text: ' ${train.lineName}', style: strong),
          ],
          TextSpan(text: ' ${trains.last.destination}'),
          if (walk)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(walkIcon, size: 14, color: t.muted),
              ),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 13, height: 1.25, color: t.muted),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: TextStyle(color: t.muted)),
          if (action != null) ...[const SizedBox(height: 8), action!],
        ],
      ),
    );
  }
}
