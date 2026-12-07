import 'package:flutter/material.dart';

import '../app/theme/app_theme.dart';
import '../data/models/day_timetable.dart';
import '../data/models/departure.dart';
import 'connection_label.dart';
import 'route_text.dart';
import 'train_label.dart';
import '../l10n/l10n.dart';

/// The trip of the first train, like a small route map: a walk to the first station,
/// the train, each change and the train to take there, a walk at the end, joined by a
/// vertical line.
class RouteSteps extends StatelessWidget {
  const RouteSteps({
    super.key,
    required this.train,
    required this.route,
    required this.connections,
    this.showFirstTime = false,
    this.stepHeight,
  });

  final Departure train;
  final TripRoute route;

  /// The train at each change, as far as it is known.
  final List<Departure> connections;

  /// Show the first train with its time, as the trains after it.
  final bool showFirstTime;

  /// Fixed height of each step, for lists with a known row height. Null: as tall as needed.
  final double? stepHeight;

  /// Number of steps [build] draws, for the height of a row that holds them.
  static int count(TripRoute route, int connections) =>
      (route.walkStart != null ? 1 : 0) +
      1 +
      (route.changes.isEmpty ? 2 * connections : route.changes.length + connections.clamp(0, route.changes.length)) +
      (route.walkEnd != null ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final strong = TextStyle(fontWeight: FontWeight.w600, color: t.text);
    Widget note(List<InlineSpan> spans) => Text.rich(
      TextSpan(children: spans),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 13, color: t.muted),
    );
    Widget icon(IconData data) => Icon(data, size: 16, color: t.muted);

    final steps = <(Widget, Widget)>[
      if (route.walkStart != null) (icon(walkIcon), note(walkStartSpans(route.walkStart!, strong))),
      (
        _Dot(color: t.text),
        showFirstTime ? ConnectionLabel(connection: train, showIcon: false) : TrainLabel(train: train),
      ),
      for (final (i, change) in route.changes.indexed) ...[
        (icon(changeIcon(change)), note(changeSpans(change, strong))),
        if (i < connections.length) (_Dot(color: t.text), ConnectionLabel(connection: connections[i], showIcon: false)),
      ],
      // Changes the timetable does not name: only the known trains.
      if (route.changes.isEmpty)
        for (final next in connections) ...[
          (icon(transferIcon), note([TextSpan(text: l10n.transfer)])),
          (_Dot(color: t.text), ConnectionLabel(connection: next, showIcon: false)),
        ],
      if (route.walkEnd != null) (icon(walkIcon), note(walkEndSpans(route.walkEnd!, strong))),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, (node, child)) in steps.indexed)
          _Step(node: node, above: i > 0, below: i < steps.length - 1, height: stepHeight, child: child),
      ],
    );
  }
}

/// One row of [RouteSteps]: a node on the line, then its text.
class _Step extends StatelessWidget {
  const _Step({required this.node, required this.child, this.above = false, this.below = false, this.height});

  final Widget node;
  final Widget child;
  final double? height;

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
    final fixed = height;
    final row = Row(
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
    );
    return fixed == null ? IntrinsicHeight(child: row) : SizedBox(height: fixed, child: row);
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
