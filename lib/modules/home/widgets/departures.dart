import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/time_format.dart';
import '../../../data/models/departure.dart';
import '../../../shared/connection_label.dart';
import '../../../shared/train_label.dart';

/// The next departures: the first one large, then the rest, each with its line and
/// destination. [connections] holds the train to take at the change station [transferAt].
///
/// With a change, the first train shows the whole trip as steps joined by a line:
/// the train, the change station, the train to take there. The later trains show
/// their connection on a second line.
class Departures extends StatelessWidget {
  const Departures({
    super.key,
    required this.next,
    required this.now,
    this.connections = const {},
    this.transferAt,
  });

  final List<Departure> next;
  final DateTime now;
  final Map<Departure, Departure> connections;
  final String? transferAt;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final first = next.first;
    final later = next.skip(1);
    final firstConnection = connections[first];
    final change = transferAt != null || connections.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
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
              _Tag(label: 'mañana', color: t.muted, background: t.background),
            ],
            const Spacer(),
            _Tag(label: formatUntil(first.at, now), color: t.accent, background: t.accentSoft),
          ],
        ),
        const SizedBox(height: 8),
        if (change)
          _TransferSteps(train: first, station: transferAt, connection: firstConnection)
        else
          TrainLabel(train: first),
        if (later.isNotEmpty) ...[
          SizedBox(height: change ? 14 : 12),
          // One train per row, because each one has its own label.
          for (final (i, train) in later.indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : (change ? 10 : 6)),
              child: _LaterRow(train: train, connection: connections[train], now: now, first: first.at),
            ),
        ],
      ],
    );
  }
}

/// The trip of the first train, like a small route map: the train, the change
/// station and the train to take there, joined by a vertical line.
class _TransferSteps extends StatelessWidget {
  const _TransferSteps({required this.train, required this.station, required this.connection});

  final Departure train;

  /// Name of the change station. Null when the timetable does not give it.
  final String? station;

  /// The train at the change station. Null when it is not known.
  final Departure? connection;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final second = connection;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Step(node: _Dot(color: t.text), below: true, child: TrainLabel(train: train)),
        _Step(
          node: Icon(transferIcon, size: 16, color: t.muted),
          above: true,
          below: second != null,
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Transbordo'),
                if (station != null) ...[
                  const TextSpan(text: ' en '),
                  TextSpan(text: station, style: TextStyle(fontWeight: FontWeight.w600, color: t.text)),
                ],
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: t.muted),
          ),
        ),
        if (second != null)
          _Step(
            node: _Dot(color: t.text),
            above: true,
            child: ConnectionLabel(connection: second, showIcon: false),
          ),
      ],
    );
  }
}

/// One row of [_TransferSteps]: a node on the line, then its text.
class _Step extends StatelessWidget {
  const _Step({required this.node, required this.child, this.above = false, this.below = false});

  final Widget node;
  final Widget child;

  /// Draw the line above or below the node.
  final bool above;
  final bool below;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    Widget rail(bool visible) => Expanded(
          child: Center(child: Container(width: 2, color: visible ? t.faint : Colors.transparent)),
        );

    // Rows touch, so the line runs on from one node to the next.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 16, child: Column(children: [rail(above), node, rail(below)])),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Align(alignment: Alignment.centerLeft, child: child),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// A later train: time and label, and under the label the train to take at the
/// change station, if there is one.
class _LaterRow extends StatelessWidget {
  const _LaterRow({required this.train, required this.connection, required this.now, required this.first});

  final Departure train;
  final Departure? connection;
  final DateTime now;
  final DateTime first;

  @override
  Widget build(BuildContext context) {
    final time = _LaterTime(time: train.at, now: now, first: first);
    final second = connection;
    if (second == null) {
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
              const SizedBox(height: 3),
              ConnectionLabel(connection: second),
            ],
          ),
        ),
      ],
    );
  }
}

class _LaterTime extends StatelessWidget {
  const _LaterTime({required this.time, required this.now, required this.first});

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
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: t.muted, fontFeatures: tabular),
        ),
        if (isAfterToday(time, now) && !isAfterToday(first, now))
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text('mañana', style: TextStyle(fontSize: 12, color: t.faint)),
          ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color, required this.background});

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color, fontFeatures: tabular),
      ),
    );
  }
}
