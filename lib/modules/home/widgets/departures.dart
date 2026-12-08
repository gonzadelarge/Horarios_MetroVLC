import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/time_format.dart';
import '../../../data/models/day_timetable.dart';
import '../../../data/models/departure.dart';
import '../../../shared/connection_label.dart';
import '../../../shared/route_steps.dart';
import '../../../shared/route_text.dart';
import '../../../shared/train_label.dart';
import '../../../l10n/l10n.dart';

/// The next departures: the first one large, then the rest, each with its line and
/// destination. [connections] holds the trains to take at each change of [route].
///
/// With a change or a walk, the first train shows the whole trip as steps joined by a
/// line: a walk to the first station, the train, each change and the train to take
/// there, a walk at the end. The later trains show their connections below them.
class Departures extends StatelessWidget {
  const Departures({
    super.key,
    required this.next,
    required this.now,
    this.connections = const {},
    this.route,
    this.durationMinutes,
  });

  final List<Departure> next;
  final DateTime now;
  final Map<Departure, List<Departure>> connections;

  /// The changes and walks of the trip. Null or direct: one train, no steps.
  final TripRoute? route;

  /// Minutes of the trip, shown next to the first time as a timer icon and "31 min". Null: not shown.
  final int? durationMinutes;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final first = next.first;
    final later = next.skip(1);
    final trip = route ?? const TripRoute();
    final change = !trip.isDirect || connections.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // The time, the "mañana" tag and the duration sit on the time's baseline,
            // so the duration lines up with the bottom of the digits.
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    formatTime(first.at),
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w600,
                      height: 1,
                      letterSpacing: -1.2,
                      color: t.text,
                      fontFeatures: tabular,
                    ),
                  ),
                  if (isAfterToday(first.at, now)) ...[
                    const SizedBox(width: 10),
                    _Tag(
                      label: l10n.tomorrowTag,
                      color: t.muted,
                      background: t.background,
                    ),
                  ],
                  // One text with the icon inside, so on a narrow card it is clipped
                  // instead of overflowing.
                  if (durationMinutes != null)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: Icon(
                                    Icons.timer,
                                    size: 15,
                                    color: t.muted,
                                  ),
                                ),
                              ),
                              TextSpan(
                                text: l10n.durationShort(durationMinutes!),
                              ),
                            ],
                          ),
                          semanticsLabel: l10n.tripMinutes(durationMinutes!),
                          style: TextStyle(
                            fontSize: 13,
                            color: t.muted,
                            fontFeatures: tabular,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          softWrap: false,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            _Tag(
              label: formatUntil(first.at, now),
              color: t.accent,
              background: t.accentSoft,
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (change)
          RouteSteps(
            train: first,
            route: trip,
            connections: connections[first] ?? const [],
          )
        else
          TrainLabel(train: first),
        if (later.isNotEmpty) ...[
          SizedBox(height: change ? 14 : 12),
          // One train per row, because each one has its own label.
          for (final (i, train) in later.indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : (change ? 10 : 6)),
              child: _LaterRow(
                train: train,
                connections: connections[train] ?? const [],
                route: trip,
                now: now,
                first: first.at,
              ),
            ),
        ],
      ],
    );
  }
}

/// A later train: time and label, and under the label the train to take at each
/// change, if there is one.
class _LaterRow extends StatelessWidget {
  const _LaterRow({
    required this.train,
    required this.connections,
    required this.route,
    required this.now,
    required this.first,
  });

  final Departure train;
  final List<Departure> connections;
  final TripRoute route;
  final DateTime now;
  final DateTime first;

  @override
  Widget build(BuildContext context) {
    final time = _LaterTime(time: train.at, now: now, first: first);
    if (connections.isEmpty) {
      return Row(
        children: [
          time,
          const SizedBox(width: 12),
          Expanded(child: TrainLabel(train: train)),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        time,
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrainLabel(train: train),
              for (final (i, next) in connections.indexed) ...[
                const SizedBox(height: 3),
                ConnectionLabel(
                  connection: next,
                  icon: i < route.changes.length
                      ? changeIcon(route.changes[i])
                      : transferIcon,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LaterTime extends StatelessWidget {
  const _LaterTime({
    required this.time,
    required this.now,
    required this.first,
  });

  final DateTime time;
  final DateTime now;
  final DateTime first;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          formatTime(time),
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: t.muted,
            fontFeatures: tabular,
          ),
        ),
        if (isAfterToday(time, now) && !isAfterToday(first, now))
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              l10n.tomorrowTag,
              style: TextStyle(fontSize: 12, color: t.faint),
            ),
          ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: color,
          fontFeatures: tabular,
        ),
      ),
    );
  }
}
