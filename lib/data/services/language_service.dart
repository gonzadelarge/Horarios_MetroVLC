import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../l10n/l10n.dart';
import '../storage/local_store.dart';

/// The language picked in "Información". [system] follows the phone.
enum AppLanguage {
  system,
  es,
  ca;

  static AppLanguage parse(Object? value) => switch (value) {
    'es' => es,
    'ca' => ca,
    _ => system,
  };
}

/// Catalan when the phone's first Spanish or Catalan language is Catalan, Spanish
/// in every other case (also for a phone in English or French).
Locale resolveLocale(AppLanguage choice, List<Locale> deviceLocales) => switch (choice) {
  AppLanguage.es => spanish,
  AppLanguage.ca => catalan,
  AppLanguage.system =>
    deviceLocales.map((l) => l.languageCode).firstWhere((c) => c == 'ca' || c == 'es', orElse: () => 'es') == 'ca'
        ? catalan
        : spanish,
};

/// Keeps the app language: the stored choice, or the phone's language when there is
/// none. Changes [l10n] and rebuilds the app when either changes.
class LanguageService extends GetxService with WidgetsBindingObserver {
  LanguageService(this._store, {List<Locale> Function()? deviceLocales})
    : _deviceLocales = deviceLocales ?? (() => WidgetsBinding.instance.platformDispatcher.locales);

  /// Stored value: `es` or `ca`. Missing means "follow the phone".
  static const storageKey = 'language';

  final LocalStore _store;
  final List<Locale> Function() _deviceLocales;

  final choice = AppLanguage.system.obs;

  /// The locale for [store]'s choice and the phone's languages, for `main()` before
  /// the first frame.
  static Locale initialLocale(LocalStore store, List<Locale> deviceLocales) =>
      resolveLocale(AppLanguage.parse(store.read<String>(storageKey)), deviceLocales);

  @override
  void onInit() {
    super.onInit();
    choice.value = AppLanguage.parse(_store.read<String>(storageKey));
    setAppLocale(resolveLocale(choice.value, _deviceLocales()));
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (choice.value == AppLanguage.system) _apply();
  }

  Future<void> select(AppLanguage language) async {
    choice.value = language;
    if (language == AppLanguage.system) {
      await _store.remove(storageKey);
    } else {
      await _store.write(storageKey, language.name);
    }
    await _apply();
  }

  Future<void> _apply() async {
    final locale = resolveLocale(choice.value, _deviceLocales());
    if (locale == appLocale) return;
    setAppLocale(locale);
    // For GetMaterialApp's Localizations (date picker, Material texts).
    Get.locale = locale;
    _rebuildAll();
  }

  /// Widgets read [l10n] without a BuildContext, so nothing tells them the language
  /// changed: rebuild every element once. Not Get.updateLocale: it uses the hot reload
  /// hook (`performReassemble`).
  static void _rebuildAll() {
    void mark(Element element) {
      element.markNeedsBuild();
      element.visitChildren(mark);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(mark);
  }
}
