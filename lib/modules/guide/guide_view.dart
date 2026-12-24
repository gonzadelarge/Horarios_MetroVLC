import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../l10n/l10n.dart';

/// Short guide of what the app does, opened from "Información" and the release notes.
/// The icons are the ones of the buttons it explains.
class GuideView extends StatelessWidget {
  const GuideView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final sections = [
      (Icons.add_rounded, l10n.guideTripsTitle, l10n.guideTrips),
      (Icons.home_rounded, l10n.takeMeHome, l10n.guideHome),
      (Icons.navigation_rounded, l10n.goToStop, l10n.guideGoTo),
      (Icons.star_rounded, l10n.favoriteStations, l10n.guideFavorites),
      (Icons.schedule_rounded, l10n.guideDayTitle, l10n.guideDay),
      (Icons.alt_route_rounded, l10n.guideChangesTitle, l10n.guideChanges),
      (Icons.info_outline_rounded, l10n.incidents, l10n.guideIncidents),
      (Icons.near_me_rounded, l10n.guideLocationTitle, l10n.guideLocation),
      (Icons.cloud_off_rounded, l10n.guideOfflineTitle, l10n.guideOffline),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.guide)),
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 32 + MediaQuery.paddingOf(context).bottom),
        itemCount: sections.length,
        separatorBuilder: (_, _) => const SizedBox(height: 24),
        itemBuilder: (context, i) {
          final (icon, title, text) = sections[i];
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 22, color: t.accent),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: t.text)),
                    const SizedBox(height: 4),
                    Text(text, style: TextStyle(fontSize: 15, height: 1.45, color: t.muted)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
