import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/app_info.dart';
import '../../app/routes/app_routes.dart';
import '../../app/theme/app_theme.dart';
import '../../data/repositories/station_repository.dart';
import '../../data/repositories/timetable_repository.dart';
import '../../data/services/language_service.dart';
import '../../l10n/l10n.dart';
import '../../shared/open_link.dart';

/// App, version, the guide, the suggestion box, the language and the source notes the NAP licence asks for.
/// No binding: it only reads two repositories and [LanguageService].
class AboutView extends StatelessWidget {
  const AboutView({super.key});

  static const napUrl = 'https://www.transportes.gob.es/';
  static const metrovalenciaUrl = 'https://www.metrovalencia.es/';

  /// Newest GTFS feed date known to the app, "24/11/2026". Null before any download.
  static String? feedDate() {
    final dates = [
      Get.find<StationRepository>().feedDate(),
      Get.find<TimetableRepository>().newestFeedDate(),
    ].nonNulls.toList()..sort();
    if (dates.isEmpty) return null;
    final parts = dates.last.split('-');
    return parts.length == 3
        ? '${parts[2]}/${parts[1]}/${parts[0]}'
        : dates.last;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    final date = feedDate();
    final body = TextStyle(fontSize: 15, height: 1.45, color: t.text);
    final note = TextStyle(fontSize: 14, height: 1.45, color: t.muted);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.about)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Text(
            appName,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
              color: t.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(l10n.version(appVersion), style: note),
          const SizedBox(height: 16),
          _Page(icon: Icons.menu_book_rounded, label: l10n.guide, route: Routes.guide),
          _Page(icon: Icons.mail_outline_rounded, label: l10n.suggestions, route: Routes.suggestions),
          _Section(title: l10n.timetables, t: t),
          Text(l10n.napText, style: body),
          if (date != null) ...[
            const SizedBox(height: 8),
            Text(l10n.feedUpdated(date), style: note),
          ],
          const SizedBox(height: 8),
          Text(l10n.scheduledMayVary, style: note),
          _Link(label: 'transportes.gob.es', url: napUrl),
          _Section(title: l10n.noticesOverline, t: t),
          Text(l10n.noticesFrom, style: body),
          _Link(label: 'metrovalencia.es', url: metrovalenciaUrl),
          _Section(title: l10n.language, t: t),
          const _LanguagePicker(),
          const SizedBox(height: 28),
          Text(l10n.unofficial, style: TextStyle(fontSize: 12, color: t.muted)),
        ],
      ),
    );
  }
}

/// Row that opens another screen of the app.
class _Page extends StatelessWidget {
  const _Page({required this.icon, required this.label, required this.route});

  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    final t = AppTokens.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: t.accent),
      title: Text(label, style: TextStyle(fontSize: 16, color: t.text)),
      trailing: Icon(Icons.chevron_right_rounded, color: t.faint),
      onTap: () => Get.toNamed(route),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.t});

  final String title;
  final AppTokens t;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.6,
          color: t.faint,
        ),
      ),
    );
  }
}

/// Idioma del móvil, Español, Valencià. The language names stay in their own language.
class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker();

  @override
  Widget build(BuildContext context) {
    final language = Get.find<LanguageService>();
    final t = AppTokens.of(context);
    final labels = {
      AppLanguage.system: l10n.languageSystem,
      AppLanguage.es: 'Español',
      AppLanguage.ca: 'Valencià',
    };
    return Obx(
      () => RadioGroup<AppLanguage>(
        groupValue: language.choice.value,
        onChanged: (value) {
          if (value != null) language.select(value);
        },
        child: Column(
          children: [
            for (final MapEntry(key: value, value: label) in labels.entries)
              RadioListTile<AppLanguage>(
                value: value,
                contentPadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                title: Text(label, style: TextStyle(fontSize: 15, color: t.text)),
              ),
          ],
        ),
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () => openLink(url),
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        icon: const Icon(Icons.open_in_new_rounded, size: 16),
        label: Text(label),
      ),
    );
  }
}
