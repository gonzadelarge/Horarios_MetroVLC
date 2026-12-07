import 'package:flutter/material.dart';

import '../app/theme/app_theme.dart';
import '../core/time_format.dart';
import '../data/models/departure.dart';

/// Icon for a change of train, the same everywhere in the app.
const transferIcon = Icons.transfer_within_a_station_rounded;

/// The train to take at the change station: "08:28  L9 Riba-roja de Túria" after the
/// change icon. It reads like [TrainLabel] with the time in front. One text, so it is
/// cut at the end: the time and the line stay visible when the width is short.
class ConnectionLabel extends StatelessWidget {
  const ConnectionLabel({
    super.key,
    required this.connection,
    this.maxLines = 1,
    this.fontSize = 13,
    this.showIcon = true,
    this.icon = transferIcon,
  });

  /// The train at the change station.
  final Departure connection;
  final int maxLines;
  final double fontSize;

  /// False where the change icon is already drawn beside the label.
  final bool showIcon;

  /// [transferIcon], or the walk icon after a change on foot.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final strong = TextStyle(fontWeight: FontWeight.w700, color: t.text);
    return Text.rich(
      TextSpan(
        children: [
          if (showIcon)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(icon, size: fontSize + 3, color: t.muted),
              ),
            ),
          TextSpan(text: formatTime(connection.at), style: strong.copyWith(fontFeatures: tabular)),
          if (connection.lineName.isNotEmpty) TextSpan(text: '  ${connection.lineName}', style: strong),
          TextSpan(text: ' ${connection.destination}'),
        ],
      ),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: fontSize, height: 1.25, color: t.muted),
    );
  }
}
