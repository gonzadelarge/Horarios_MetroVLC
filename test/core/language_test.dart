import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horarios_metro_vlc/core/time_format.dart';
import 'package:horarios_metro_vlc/data/api/metro_api.dart';
import 'package:horarios_metro_vlc/data/models/incident.dart';
import 'package:horarios_metro_vlc/data/services/language_service.dart';
import 'package:horarios_metro_vlc/data/storage/local_store.dart';
import 'package:horarios_metro_vlc/data/storage/schema.dart';
import 'package:horarios_metro_vlc/l10n/l10n.dart';
import 'package:horarios_metro_vlc/shared/timetable_notice.dart';

void main() {
  tearDown(() => setAppLocale(spanish));

  group('language choice', () {
    const ca = Locale('ca', 'ES');
    const es = Locale('es', 'ES');
    const en = Locale('en', 'GB');

    test('follows the phone: Catalan only when it comes before Spanish', () {
      expect(resolveLocale(AppLanguage.system, const [ca]), catalan);
      expect(resolveLocale(AppLanguage.system, const [en, ca, es]), catalan);
      expect(resolveLocale(AppLanguage.system, const [es, ca]), spanish);
      expect(resolveLocale(AppLanguage.system, const [en]), spanish);
      expect(resolveLocale(AppLanguage.system, const []), spanish);
    });

    test('a choice in "Acerca de" wins over the phone', () {
      expect(resolveLocale(AppLanguage.es, const [ca]), spanish);
      expect(resolveLocale(AppLanguage.ca, const [es]), catalan);
    });

    test('the stored value is read back, anything else means the phone', () {
      expect(AppLanguage.parse('ca'), AppLanguage.ca);
      expect(AppLanguage.parse('es'), AppLanguage.es);
      expect(AppLanguage.parse(null), AppLanguage.system);
      expect(AppLanguage.parse('fr'), AppLanguage.system);
    });

    test('a store reset keeps the language', () async {
      final store = MemoryStore();
      await store.write(LanguageService.storageKey, 'ca');
      await store.write('favorites', []);
      await migrateStore(store);
      expect(store.read<String>(LanguageService.storageKey), 'ca');
      expect(store.read<Object>('favorites'), isNull);
    });
  });

  group('Catalan texts', () {
    setUp(() => setAppLocale(catalan));

    test('time until a train and the date', () {
      final now = DateTime(2026, 10, 27, 8, 0, 30);
      expect(formatUntil(DateTime(2026, 10, 27, 8, 1), now), 'ara');
      expect(formatUntil(DateTime(2026, 10, 27, 8, 5), now), "d'aquí a 4 min");
      expect(formatUntil(DateTime(2026, 10, 27, 9, 6), now), "d'aquí a 1 h 5 min");
      expect(formatDayLong(DateTime(2026, 10, 25)), 'diumenge, 25 oct');
      expect(formatWeekdayShort(DateTime(2026, 10, 31)), 'ds');
    });

    test('notices and incident categories', () {
      expect(
        TimetableNotice.of(MetroApiException('x', code: MetroApiException.noRoute))?.text,
        'No hi ha horaris per a aquest trajecte',
      );
      expect(
        const Incident(category: 'servicio_especial', priority: false, title: 'x', lines: []).categoryLabel,
        'Servei especial',
      );
    });

    test('a notice follows a language change after it was stored', () {
      setAppLocale(spanish);
      final notice = TimetableNotice.of(MetroApiException('x', code: MetroApiException.dateNotCovered));
      setAppLocale(catalan);
      expect(notice?.text, 'Horari encara no publicat per a aquest dia');
    });
  });

  test('every Spanish string has a Catalan one with the same placeholders', () {
    Map<String, dynamic> arb(String name) =>
        jsonDecode(File('lib/l10n/$name').readAsStringSync()) as Map<String, dynamic>;
    Map<String, Set<String>> texts(Map<String, dynamic> m) => {
      for (final e in m.entries)
        if (!e.key.startsWith('@')) e.key: RegExp(r'\{(\w+)\}').allMatches(e.value as String).map((x) => x[1]!).toSet(),
    };
    final es = texts(arb('app_es.arb'));
    final ca = texts(arb('app_ca.arb'));
    expect(ca.keys.toSet(), es.keys.toSet());
    for (final key in es.keys) {
      expect(ca[key], es[key], reason: key);
    }
    expect(AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(), {'es', 'ca'});
  });

  test('station names in a sentence are marked bold, in either language', () {
    const strong = TextStyle(fontWeight: FontWeight.w700);
    final spans = boldSpans('Baixa a Xàtiva i camina fins a Alacant, 5 min', ['Xàtiva', 'Alacant'], strong);
    final texts = spans.map((s) => (s as TextSpan).text).toList();
    expect(texts, ['Baixa a ', 'Xàtiva', ' i camina fins a ', 'Alacant', ', 5 min']);
    expect((spans[1] as TextSpan).style, strong);
    expect((spans[2] as TextSpan).style, isNull);
  });
}
