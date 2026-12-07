import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// The two app languages. Everything else falls back to Spanish.
const spanish = Locale('es');
const catalan = Locale('ca');

Locale _locale = spanish;
AppLocalizations _strings = lookupAppLocalizations(spanish);

/// The UI strings in the current app language. Controllers and pure helpers use it
/// too, so it does not need a [BuildContext]. Set by [setAppLocale].
AppLocalizations get l10n => _strings;

/// The current app language, [spanish] or [catalan].
Locale get appLocale => _locale;

/// Switches [l10n]. The language service calls it; tests call it to pick a language.
void setAppLocale(Locale locale) {
  _locale = locale.languageCode == catalan.languageCode ? catalan : spanish;
  _strings = lookupAppLocalizations(_locale);
}

/// [text] with the parts that were [bold] in [strong]. Each bold part is found in
/// order after the previous one, so the same name twice works.
List<InlineSpan> boldSpans(String text, List<String> bold, TextStyle strong) {
  final spans = <InlineSpan>[];
  var from = 0;
  for (final part in bold) {
    final at = part.isEmpty ? -1 : text.indexOf(part, from);
    if (at < 0) continue;
    if (at > from) spans.add(TextSpan(text: text.substring(from, at)));
    spans.add(TextSpan(text: part, style: strong));
    from = at + part.length;
  }
  if (from < text.length) spans.add(TextSpan(text: text.substring(from)));
  return spans;
}
