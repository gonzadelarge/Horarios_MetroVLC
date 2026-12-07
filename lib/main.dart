import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/app_info.dart';
import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'data/services/language_service.dart';
import 'data/storage/local_store.dart';
import 'data/storage/schema.dart';
import 'l10n/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init(GetStorageStore.boxName);
  // Before any repository reads the box.
  final store = GetStorageStore();
  await migrateStore(store);
  // The first frame is already in the right language.
  setAppLocale(LanguageService.initialLocale(store, WidgetsBinding.instance.platformDispatcher.locales));
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const HorariosMetroVlcApp());
}

class HorariosMetroVlcApp extends StatelessWidget {
  const HorariosMetroVlcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      // LanguageService changes it through Get.locale.
      locale: appLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      initialBinding: InitialBinding(),
      initialRoute: Routes.home,
      getPages: AppPages.pages,
      defaultTransition: Transition.cupertino,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.overlay(Theme.of(context).brightness),
        child: child!,
      ),
    );
  }
}
