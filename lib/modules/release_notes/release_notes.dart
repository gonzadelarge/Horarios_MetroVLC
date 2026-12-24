import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_info.dart';
import '../../app/routes/app_routes.dart';
import '../../app/theme/app_theme.dart';
import '../../data/storage/local_store.dart';
import '../../l10n/l10n.dart';

/// Version of the notes below. Change it together with the texts: a release without
/// new notes then shows nothing.
const releaseNotesVersion = '1.1.0';

/// Holds the last [releaseNotesVersion] shown on this phone.
const releaseNotesKey = 'release_notes';

/// The day after the last special timetable of these notes (Christmas and Fira
/// València, up to 2027-01-04). From then on their two notes are left out.
final _specialTimetablesOver = DateTime(2027, 1, 5);

/// Shows what is new, once per [releaseNotesVersion].
Future<void> showReleaseNotesOnce(LocalStore store, DateTime now) async {
  if (store.read<String>(releaseNotesKey) == releaseNotesVersion) return;
  final context = Get.context;
  if (context == null) return;
  // Stored before the dialog closes: closing the app with it open counts as seen.
  store.write(releaseNotesKey, releaseNotesVersion);
  final openGuide = await showDialog<bool>(
    context: context,
    builder: (_) => ReleaseNotesDialog(specialTimetables: now.isBefore(_specialTimetablesOver)),
  );
  if (openGuide ?? false) Get.toNamed(Routes.guide);
}

class ReleaseNotesDialog extends StatelessWidget {
  const ReleaseNotesDialog({super.key, required this.specialTimetables});

  final bool specialTimetables;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final notes = [
      (Icons.mail_outline_rounded, l10n.suggestions, l10n.newsSuggestions),
      (Icons.menu_book_rounded, l10n.guide, l10n.newsGuide),
      if (specialTimetables) ...[
        (Icons.calendar_month_rounded, l10n.newsChristmasTitle, l10n.newsChristmas),
        (Icons.train_rounded, l10n.newsFiraTitle, l10n.newsFira),
      ],
      (Icons.build_outlined, l10n.newsImprovementsTitle, l10n.newsImprovements),
    ];
    return AlertDialog(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      scrollable: true,
      title: Text(
        l10n.newsTitle(appVersion),
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: t.text),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (icon, title, text) in notes)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 20, color: t.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: t.text)),
                        const SizedBox(height: 2),
                        Text(text, style: TextStyle(fontSize: 14, height: 1.35, color: t.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.seeGuide)),
        FilledButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.gotIt)),
      ],
    );
  }
}
