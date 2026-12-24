import 'dart:convert';

import 'package:horarios_metro_vlc/app/routes/app_pages.dart';
import 'package:horarios_metro_vlc/app/routes/app_routes.dart';
import 'package:horarios_metro_vlc/app/theme/app_theme.dart';
import 'package:horarios_metro_vlc/core/clock.dart';
import 'package:horarios_metro_vlc/core/geo.dart';
import 'package:horarios_metro_vlc/core/time_format.dart';
import 'package:horarios_metro_vlc/data/api/metro_api.dart';
import 'package:horarios_metro_vlc/data/models/favorite_trip.dart';
import 'package:horarios_metro_vlc/data/models/station.dart';
import 'package:horarios_metro_vlc/data/repositories/favorites_repository.dart';
import 'package:horarios_metro_vlc/data/repositories/favorite_stations_repository.dart';
import 'package:horarios_metro_vlc/data/repositories/home_station_repository.dart';
import 'package:horarios_metro_vlc/data/repositories/incident_repository.dart';
import 'package:horarios_metro_vlc/data/repositories/learned_places_repository.dart';
import 'package:horarios_metro_vlc/data/repositories/station_repository.dart';
import 'package:horarios_metro_vlc/data/repositories/timetable_repository.dart';
import 'package:horarios_metro_vlc/data/services/language_service.dart';
import 'package:horarios_metro_vlc/data/services/location_service.dart';
import 'package:horarios_metro_vlc/data/storage/local_store.dart';
import 'package:horarios_metro_vlc/l10n/l10n.dart';
import 'package:horarios_metro_vlc/modules/day_view/day_view_controller.dart';
import 'package:horarios_metro_vlc/modules/home/go_to_controller.dart';
import 'package:horarios_metro_vlc/modules/home/home_controller.dart';
import 'package:horarios_metro_vlc/modules/home/nearby_controller.dart';
import 'package:horarios_metro_vlc/modules/incidents/incidents_controller.dart';
import 'package:horarios_metro_vlc/modules/release_notes/release_notes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import '../support/fake_api.dart';

class FakeLocation implements LocationService {
  FakeLocation(this.state, [this.point]);

  LocationAccess state;
  GeoPoint? point;
  bool requested = false;
  bool preciseAsked = false;
  int upgradeCalls = 0;

  @override
  Future<LocationAccess> access() async => state;

  @override
  Future<bool> request() async {
    requested = true;
    state = LocationAccess.granted;
    return true;
  }

  @override
  Future<GeoPoint?> lastKnown({required Duration maxAge}) async => point;

  @override
  Future<GeoPoint?> current({required Duration timeout, bool precise = false}) async {
    if (precise) preciseAsked = true;
    return point;
  }

  @override
  Future<void> upgradeToPrecise() async => upgradeCalls++;
}

void main() {
  // 50 m north of Colón, about 1.1 km from Aragó.
  const nearColon = GeoPoint(39.4705958, -0.3709277809);
  // About 40 m from Aragó, and more than 600 m from any other station.
  const nearArago = GeoPoint(39.4730, -0.3581);
  final clock = FixedClock(DateTime(2026, 11, 26, 8, 0));
  const trip = FavoriteTrip(aId: 120, aName: 'Aragó', bId: 70, bName: 'Colón');
  const arago = Station(id: 120, name: 'Aragó', latitude: 39.4726257324, longitude: -0.3581166565, lines: [5, 7]);
  const colon = Station(id: 70, name: 'Colón', latitude: 39.4701461792, longitude: -0.3709277809, lines: [3, 5, 7, 9]);
  const benimaclet = Station(id: 67, name: 'Benimaclet', latitude: 39.4848518372, longitude: -0.3623333275);

  late FakeApi fakeApi;

  Future<void> pumpApp(
    WidgetTester tester, {
    List<FavoriteTrip> trips = const [],
    LocationService? location,
    Station? home,
    List<Station> favoriteStations = const [],
    String timetableFile = 'timetable_arago_colon.json',
    String? timetableError,
    List<Locale> phoneLanguages = const [Locale('es', 'ES')],
    bool releaseNotesSeen = true,
  }) async {
    final store = MemoryStore();
    if (releaseNotesSeen) await store.write(releaseNotesKey, releaseNotesVersion);
    fakeApi = FakeApi(timetableFile: timetableFile)..timetableError = timetableError;
    final api = MetroApi(fakeApi.client, baseUrl: FakeApi.url, token: FakeApi.token, now: clock.now);
    final favorites = FavoritesRepository(store);
    for (final t in trips) {
      await favorites.add(t);
    }
    Get.put<Clock>(clock);
    Get.put<MetroApi>(api);
    Get.put(StationRepository(api, store, clock));
    Get.put(TimetableRepository(api, store, clock));
    final homeRepo = Get.put(HomeStationRepository(store));
    if (home != null) await homeRepo.set(home);
    final favoriteRepo = Get.put(FavoriteStationsRepository(store));
    for (final s in favoriteStations) {
      await favoriteRepo.add(s);
    }
    Get.put(IncidentRepository(api, store, clock));
    Get.put(favorites);
    Get.put(LearnedPlacesRepository(store, clock));
    Get.put<LocalStore>(store);
    Get.put<LocationService>(location ?? FakeLocation(LocationAccess.denied));
    // Spanish unless a test asks for another phone language: most tests find Spanish texts.
    Get.put(LanguageService(store, deviceLocales: () => phoneLanguages));

    await tester.pumpWidget(GetMaterialApp(
      theme: AppTheme.light(),
      locale: appLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      initialRoute: Routes.home,
      getPages: AppPages.pages,
    ));
    await tester.pump();
    await tester.pump();
  }

  /// Picks [name] in the open station picker through its search field.
  Future<void> pickInPicker(WidgetTester tester, String name) async {
    await tester.enterText(find.byType(TextField), name);
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  tearDown(() {
    // Stops the tickers and lifecycle observers.
    Get.delete<HomeController>(force: true);
    Get.delete<IncidentsController>(force: true);
    Get.delete<NearbyController>(force: true);
    Get.delete<GoToController>(force: true);
    Get.delete<DayViewController>(force: true);
    Get.delete<LanguageService>(force: true);
    Get.reset();
    setAppLocale(spanish);
  });

  testWidgets('shows the empty state without trips', (tester) async {
    await pumpApp(tester);

    expect(find.text('Aún no tienes trayectos'), findsOneWidget);
    expect(find.text('Añadir trayecto'), findsOneWidget);
  });

  testWidgets('shows both directions with the next departure, its line and destination', (tester) async {
    await pumpApp(tester, trips: [trip]);

    // One route line per card, in both directions.
    final routes = find.textContaining(RegExp('^(Aragó|Colón)￼(Aragó|Colón)\$'), findRichText: true);
    expect(routes, findsNWidgets(2));
    // The fixture serves both directions: next train 08:04 L5 Aeroport, then 08:11 L7, 08:19 L5.
    final first = DateTime(2026, 11, 26, 8, 4);
    expect(find.text(formatTime(first)), findsNWidgets(2));
    expect(find.text(formatUntil(first, clock.now())), findsNWidgets(2));
    expect(find.text('L5'), findsNWidgets(4));
    expect(find.text('L7'), findsNWidgets(2));
    expect(find.text('Torrent Avinguda'), findsNWidgets(2));
  });

  testWidgets('a trip the API has no route for says so instead of failing', (tester) async {
    await pumpApp(tester, trips: [trip], timetableError: MetroApiException.noRoute);
    await tester.pumpAndSettle();

    expect(find.text('Sin horarios para este trayecto'), findsNWidgets(2));
    expect(find.text('Reintentar'), findsNothing);
    expect(find.textContaining('Sin conexión'), findsNothing);
  });

  testWidgets('a day the feed does not cover says so', (tester) async {
    await pumpApp(tester, trips: [trip], timetableError: MetroApiException.dateNotCovered);
    await tester.pumpAndSettle();

    expect(find.text('Horario aún no publicado para este día'), findsNWidgets(2));
  });

  testWidgets('the x on a card deletes the trip after confirming', (tester) async {
    await pumpApp(tester, trips: [trip]);

    await tester.tap(find.byTooltip('Eliminar trayecto').first);
    await tester.pumpAndSettle();
    expect(find.text('Se eliminarán los dos sentidos del trayecto.'), findsOneWidget);
    // The sheet must be opaque, or the bottom bar shows through it.
    final sheet = tester.widget<Material>(
      find.descendant(of: find.byType(BottomSheet), matching: find.byType(Material)).first,
    );
    expect(sheet.color, AppTokens.light.surface);

    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar trayecto'));
    await tester.pumpAndSettle();
    expect(find.text('Aún no tienes trayectos'), findsOneWidget);
  });

  testWidgets('incidents tab shows the count, the category and the lines of each notice', (tester) async {
    // Tall enough for the three notices and the source line.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);

    // Badge on the bottom bar.
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('Incidencias'));
    await tester.pumpAndSettle();
    expect(find.text('INCIDENCIA'), findsOneWidget);
    expect(find.text('SERVICIO ESPECIAL'), findsNWidgets(2));
    expect(find.text('L4'), findsNWidgets(2));
    expect(find.text('L10'), findsOneWidget);
    // Small tags side by side, not one row per line across the whole card.
    expect(tester.getTopLeft(find.text('L2')).dy, tester.getTopLeft(find.text('L1')).dy);
    expect(tester.getTopLeft(find.text('L2')).dx, greaterThan(tester.getTopLeft(find.text('L1')).dx));
    expect(tester.getSize(find.ancestor(of: find.text('L1'), matching: find.byType(Container)).first).width,
        lessThan(60));
    expect(find.textContaining('Por reorganización del servicio'), findsOneWidget);
    expect(find.text('Ver en metrovalencia.es'), findsNWidgets(2));
    expect(find.text('Fuente: metrovalencia.es'), findsOneWidget);
  });

  testWidgets('the incidents badge goes once the notices are seen, and comes back for new ones', (tester) async {
    await pumpApp(tester);
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('Incidencias'));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsNothing);
    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsNothing);

    // A new notice on the next download: the badge counts only that one.
    fakeApi.extraIncident = 'Nuevo aviso de prueba';
    await Get.find<IncidentsController>().load();
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('"Información" shows the source notes and the feed date', (tester) async {
    // Tall enough for the whole page.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, trips: [trip]);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Información'));
    await tester.pumpAndSettle();

    expect(find.text('App no oficial.'), findsOneWidget);
    expect(find.textContaining('Powered by MITRAMS'), findsOneWidget);
    expect(find.text('Datos de horarios actualizados el 24/11/2026'), findsOneWidget);
    expect(find.text('Avisos de metrovalencia.es'), findsOneWidget);
  });

  group('release notes', () {
    testWidgets('are shown once, with the special timetables', (tester) async {
      await pumpApp(tester, releaseNotesSeen: false);
      await tester.pumpAndSettle();

      expect(find.text('Novedades de la versión 1.1.0'), findsOneWidget);
      expect(find.text('Horarios de Navidad'), findsOneWidget);
      expect(find.text('Fira València'), findsOneWidget);
      await tester.tap(find.text('Entendido'));
      await tester.pumpAndSettle();
      expect(find.byType(ReleaseNotesDialog), findsNothing);

      // The next start.
      await showReleaseNotesOnce(Get.find<LocalStore>(), clock.now());
      await tester.pumpAndSettle();
      expect(find.byType(ReleaseNotesDialog), findsNothing);
    });

    testWidgets('open the guide', (tester) async {
      await pumpApp(tester, releaseNotesSeen: false);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver la guía'));
      await tester.pumpAndSettle();

      expect(find.text('Guarda tus trayectos'), findsOneWidget);
    });

    testWidgets('leave Christmas and Fira València out from 5 January on', (tester) async {
      await pumpApp(tester);
      showReleaseNotesOnce(MemoryStore(), DateTime(2027, 1, 5));
      await tester.pumpAndSettle();

      expect(find.text('Buzón de sugerencias'), findsOneWidget);
      expect(find.text('Horarios de Navidad'), findsNothing);
      expect(find.text('Fira València'), findsNothing);
    });

    testWidgets('fit a narrow phone with large text, in Valencian', (tester) async {
      tester.view.physicalSize = const Size(320, 560);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester);
      setAppLocale(catalan);
      showReleaseNotesOnce(MemoryStore(), DateTime(2026, 12, 24));
      await tester.pumpAndSettle();

      expect(find.byType(ReleaseNotesDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('suggestion box', () {
    Future<void> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpApp(tester);
      await tester.tap(find.byTooltip('Información'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buzón de sugerencias'));
      await tester.pumpAndSettle();
    }

    Future<void> fill(WidgetTester tester) async {
      await tester.enterText(find.byType(TextFormField).at(0), ' Ana ');
      await tester.enterText(find.byType(TextFormField).at(1), 'ana@example.com ');
      await tester.enterText(find.byType(TextFormField).at(2), 'Falta mi parada');
    }

    Iterable<dynamic> sent() => fakeApi.requests.where((r) => r.url.path == '/v2/suggestions');

    testWidgets('asks for the three fields before sending', (tester) async {
      await open(tester);
      await tester.tap(find.text('Enviar'));
      await tester.pumpAndSettle();

      expect(find.text('Escribe tu nombre'), findsOneWidget);
      expect(find.text('Escribe un correo válido'), findsOneWidget);
      expect(find.text('Escribe tu mensaje'), findsOneWidget);
      expect(sent(), isEmpty);
    });

    testWidgets('sends the message and goes back', (tester) async {
      await open(tester);
      await fill(tester);
      await tester.tap(find.text('Enviar'));
      await tester.pumpAndSettle();

      expect(jsonDecode(sent().single.body as String),
          {'name': 'Ana', 'email': 'ana@example.com', 'text': 'Falta mi parada', 'appVersion': '1.1.0'});
      expect(find.text('Mensaje enviado. Gracias.'), findsOneWidget);
      expect(find.text('Enviar'), findsNothing);
    });

    testWidgets('keeps the text when it fails', (tester) async {
      await open(tester);
      await fill(tester);
      fakeApi.suggestionStatus = 429;
      await tester.tap(find.text('Enviar'));
      await tester.pumpAndSettle();
      expect(find.text('Hay demasiados mensajes ahora. Inténtalo más tarde.'), findsOneWidget);

      fakeApi.down = true;
      await tester.tap(find.text('Enviar'));
      await tester.pumpAndSettle();
      expect(find.text('No se pudo enviar. Inténtalo de nuevo.'), findsOneWidget);
      expect(find.text('Falta mi parada'), findsOneWidget);
    });
  });

  group('language', () {
    testWidgets('a phone in Catalan gets the app in Catalan', (tester) async {
      await pumpApp(tester, phoneLanguages: const [Locale('ca', 'ES')]);

      expect(find.text('Encara no tens trajectes'), findsOneWidget);
      expect(find.text('Inici'), findsOneWidget);
      expect(find.text('Incidències'), findsOneWidget);
    });

    testWidgets('"Información" switches to Valencià and back to the phone language', (tester) async {
      // Tall enough for the whole page.
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpApp(tester, trips: [trip]);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Información'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Valencià'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Valencià'));
      await tester.pumpAndSettle();

      expect(find.text('Informació'), findsOneWidget);
      expect(find.text("Dades d'horaris actualitzades el 24/11/2026"), findsOneWidget);
      expect(Get.find<LocalStore>().read<String>('language'), 'ca');

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Inici'), findsOneWidget);
      expect(find.text('Horaris'), findsOneWidget);

      await tester.tap(find.byTooltip('Informació'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Idioma del mòbil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Idioma del mòbil'));
      await tester.pumpAndSettle();

      expect(find.text('Idioma del móvil'), findsOneWidget);
      expect(Get.find<LocalStore>().read<String>('language'), isNull);
    });
  });

  group('go home', () {
    testWidgets('a long press on casa changes the home station', (tester) async {
      await pumpApp(tester, location: FakeLocation(LocationAccess.granted, nearArago), home: colon);
      await tester.pumpAndSettle();

      await tester.longPress(find.byIcon(Icons.home_rounded));
      await tester.pumpAndSettle();

      expect(find.text('¿Cuál es tu parada de casa?'), findsOneWidget);
    });

    testWidgets('one nearby station goes straight to the next trains', (tester) async {
      final location = FakeLocation(LocationAccess.granted, nearArago);
      await pumpApp(tester, location: location, home: colon);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Llévame a casa'));
      await tester.pumpAndSettle();

      // The fake has a recent position, so no new fix is needed.
      expect(location.preciseAsked, isFalse);
      expect(location.upgradeCalls, 1);
      expect(find.text('Aragó  →  Colón'), findsOneWidget);
      expect(find.text('Ver todo el horario'), findsOneWidget);
    });

    testWidgets('two stations about as close are offered before any trains', (tester) async {
      // Halfway between Colón and Àngel Guimerà: Xàtiva, Pl. Espanya and Àngel Guimerà are
      // within 400 m of the nearest one. Casa is Aragó.
      await pumpApp(
        tester,
        location: FakeLocation(LocationAccess.granted, const GeoPoint(39.4702243805, -0.3779819459)),
        home: arago,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Llévame a casa'));
      await tester.pumpAndSettle();

      expect(find.text('¿Desde qué parada sales?'), findsOneWidget);
      expect(find.text('Ver todo el horario'), findsNothing);

      await tester.tap(find.text('Xàtiva'));
      await tester.pumpAndSettle();

      expect(find.text('Xàtiva  →  Aragó'), findsOneWidget);
      expect(find.text('Ver todo el horario'), findsOneWidget);
    });

    testWidgets('being at the home station says so', (tester) async {
      await pumpApp(tester, location: FakeLocation(LocationAccess.granted, nearArago), home: arago);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Llévame a casa'));
      await tester.pumpAndSettle();

      expect(find.text('Ya estás en tu parada de casa'), findsOneWidget);
    });

    testWidgets('without a home station it opens the picker first', (tester) async {
      await pumpApp(tester, location: FakeLocation(LocationAccess.granted, nearArago));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Llévame a casa'));
      await tester.pumpAndSettle();

      expect(find.text('¿Cuál es tu parada de casa?'), findsOneWidget);
    });
  });

  testWidgets('the day view shows the second train of a trip with a change', (tester) async {
    await pumpApp(tester, timetableFile: 'timetable_safranar_masia.json');
    await tester.pumpAndSettle();

    Get.toNamed(
      Routes.dayView,
      arguments: const TripDirection(
        originId: 21,
        originName: 'Safranar',
        destinationId: 185,
        destinationName: 'Masia de Traver',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Transbordo en Àngel Guimerà'), findsOneWidget);
    expect(find.textContaining('Riba-roja de Túria', findRichText: true), findsWidgets);
    // First leg on its own label, the L9 inside each connection label.
    expect(find.text('L1'), findsWidgets);
    expect(find.textContaining(' L9 ', findRichText: true), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the day view lists today and tomorrow together; Mañana scrolls to its band', (tester) async {
    await pumpApp(tester);
    await tester.pumpAndSettle();

    Get.toNamed(
      Routes.dayView,
      arguments: const TripDirection(originId: 1, originName: 'Aragón', destinationId: 2, destinationName: 'Colón'),
    );
    await tester.pumpAndSettle();

    final controller = Get.find<DayViewController>();
    expect(controller.nextDay.value, isNotNull);
    expect(controller.rows.where((r) => r.divider != null), hasLength(1));
    expect(controller.shownDay.value, controller.today);
    final before = controller.scroll.offset;

    await tester.tap(find.text('Mañana'));
    await tester.pumpAndSettle();

    expect(controller.date.value, controller.today, reason: 'no new day is loaded');
    expect(controller.shownDay.value, controller.tomorrow);
    expect(controller.scroll.offset, greaterThan(before));
    expect(find.textContaining('Mañana ·'), findsOneWidget);

    await tester.tap(find.text('Hoy'));
    await tester.pumpAndSettle();
    expect(controller.shownDay.value, controller.today);
    expect(controller.scroll.offset, before);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the day view switches between the fastest route and fewer changes', (tester) async {
    await pumpApp(tester, timetableFile: 'timetable_benimaclet_cid_fastest.json');
    fakeApi.fewestFile = 'timetable_benimaclet_cid_fewest.json';
    await tester.pumpAndSettle();

    Get.toNamed(
      Routes.dayView,
      arguments: const TripDirection(
        originId: 105,
        originName: 'Benimaclet',
        destinationId: 73,
        destinationName: 'Av. del Cid',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Más rápida · Trayecto 20 min'), findsOneWidget);
    expect(find.text('Transbordo en Empalme', findRichText: true), findsOneWidget);
    expect(find.text('Transbordo en Àngel Guimerà', findRichText: true), findsOneWidget);
    expect(fakeApi.requests.where((r) => r.url.queryParameters['route'] == 'fewest'), isEmpty);

    // A row opens into the whole trip: the station of each change, the train there.
    final firstRow = find.byIcon(Icons.expand_more_rounded).first;
    await tester.tap(firstRow);
    await tester.pumpAndSettle();
    expect(find.text('Transbordo en Empalme', findRichText: true), findsNWidgets(2));
    expect(find.text('Transbordo en Àngel Guimerà', findRichText: true), findsNWidgets(2));
    expect(find.byIcon(Icons.expand_less_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Elegir ruta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Menos transbordos'));
    await tester.pumpAndSettle();

    expect(fakeApi.requests.where((r) => r.url.queryParameters['route'] == 'fewest'), isNotEmpty);
    expect(find.text('Transbordo en Benimaclet', findRichText: true), findsOneWidget);
    expect(find.textContaining('Menos transbordos · Trayecto 43 min'), findsOneWidget);
    expect(find.byIcon(Icons.expand_less_rounded), findsNothing);
    expect(find.text('Transbordo en Empalme', findRichText: true), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the day view says where the times are after a walk at the start', (tester) async {
    await pumpApp(tester, timetableFile: 'timetable_alacant_colon.json');
    await tester.pumpAndSettle();

    Get.toNamed(
      Routes.dayView,
      arguments: const TripDirection(originId: 190, originName: 'Alacant', destinationId: 70, destinationName: 'Colón'),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Ve a pie hasta Xàtiva, 5 min', findRichText: true), findsOneWidget);
    expect(find.textContaining('Las horas son de salida desde allí', findRichText: true), findsOneWidget);
    // Same answer for both routes: no switch.
    expect(find.byTooltip('Elegir ruta'), findsNothing);
    expect(find.textContaining('Más rápida'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  group('favourite stations', () {
    Future<void> openFavorites(WidgetTester tester) async {
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Estaciones favoritas'));
      await tester.pumpAndSettle();
    }

    testWidgets('tapping a favourite shows trains from the nearest station', (tester) async {
      await pumpApp(
        tester,
        location: FakeLocation(LocationAccess.granted, nearArago),
        favoriteStations: [benimaclet],
      );
      await openFavorites(tester);

      await tester.tap(find.text('Benimaclet'));
      await tester.pumpAndSettle();

      expect(find.text('Aragó  →  Benimaclet'), findsOneWidget);
      expect(find.text('Cambiar casa'), findsNothing);
    });

    testWidgets('any station can be picked and is reached from the nearest one', (tester) async {
      await pumpApp(tester, location: FakeLocation(LocationAccess.granted, nearArago));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Ir a una parada'));
      await tester.pumpAndSettle();
      expect(find.text('¿A qué parada vas?'), findsOneWidget);
      await pickInPicker(tester, 'Colón');

      expect(find.text('Aragó  →  Colón'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a four-train trip fits in the sheet of a small phone', (tester) async {
      // The test font is about twice as wide as a real one: 400 px is a narrow phone.
      tester.view.physicalSize = const Size(400, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpApp(
        tester,
        location: FakeLocation(LocationAccess.granted, nearArago),
        favoriteStations: [benimaclet],
        timetableFile: 'timetable_terramelar_oceanografic.json',
      );
      await openFavorites(tester);
      await tester.tap(find.text('Benimaclet'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Aragó  →  Benimaclet'), findsOneWidget);
      expect(find.text('Baja en Xàtiva y ve a pie a Alacant, 5 min', findRichText: true), findsOneWidget);
    });

    testWidgets('the small button changes the origin in the open card', (tester) async {
      await pumpApp(
        tester,
        location: FakeLocation(LocationAccess.granted, nearArago),
        favoriteStations: [benimaclet],
      );
      await openFavorites(tester);
      await tester.tap(find.text('Benimaclet'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Cambiar origen'));
      await tester.pumpAndSettle();
      expect(find.text('¿Desde dónde sales?'), findsOneWidget);
      await pickInPicker(tester, 'Colón');

      expect(find.text('Colón  →  Benimaclet'), findsOneWidget);
    });

    testWidgets('a favourite can be added and removed, up to three', (tester) async {
      await pumpApp(tester, location: FakeLocation(LocationAccess.granted, nearArago));
      await openFavorites(tester);
      expect(find.text('Añadir estación'), findsOneWidget);

      await tester.tap(find.text('Añadir estación'));
      await tester.pumpAndSettle();
      await pickInPicker(tester, 'Colón');
      expect(find.byTooltip('Quitar Colón'), findsOneWidget);

      await tester.tap(find.byTooltip('Quitar Colón'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Quitar Colón'), findsNothing);

      final repo = Get.find<FavoriteStationsRepository>();
      for (final (i, id) in [1, 2, 3, 4].indexed) {
        final added = await repo.add(Station(id: id, name: '$id', latitude: 0, longitude: 0));
        expect(added, i < 3);
      }
      await tester.pump();
      expect(find.text('Añadir estación'), findsNothing);
    });
  });

  group('location', () {
    Finder route(String from, String to) =>
        find.textContaining(RegExp('^$from￼$to\$'), findRichText: true);

    testWidgets('without location the saved order stays and nothing is marked', (tester) async {
      await pumpApp(tester, trips: [trip]);

      expect(tester.getTopLeft(route('Aragó', 'Colón')).dy, lessThan(tester.getTopLeft(route('Colón', 'Aragó')).dy));
      expect(find.text('Cerca de ti'), findsNothing);
      expect(find.text('Activar'), findsNothing);
    });

    testWidgets('near Colón the Colón card moves to the top and is marked', (tester) async {
      await pumpApp(tester, trips: [trip], location: FakeLocation(LocationAccess.granted, nearColon));
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(route('Colón', 'Aragó')).dy, lessThan(tester.getTopLeft(route('Aragó', 'Colón')).dy));
      expect(find.text('Cerca de ti'), findsOneWidget);
    });

    testWidgets('asks once with an in-app card before the system dialog', (tester) async {
      final location = FakeLocation(LocationAccess.notAsked, nearColon);
      await pumpApp(tester, trips: [trip], location: location);
      await tester.pumpAndSettle();
      expect(find.text('Destacar el trayecto según dónde estés'), findsOneWidget);

      await tester.tap(find.text('Activar'));
      await tester.pumpAndSettle();

      expect(location.requested, isTrue);
      expect(find.text('Destacar el trayecto según dónde estés'), findsNothing);
      expect(find.text('Cerca de ti'), findsOneWidget);
    });

    testWidgets('"Ahora no" hides the card for good', (tester) async {
      await pumpApp(tester, trips: [trip], location: FakeLocation(LocationAccess.notAsked));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ahora no'));
      await tester.pumpAndSettle();
      expect(find.text('Activar'), findsNothing);

      await Get.find<NearbyController>().locate(trip.directions);
      await tester.pump();
      expect(find.text('Activar'), findsNothing);
    });

    testWidgets('opening a card far from saved stations learns the place', (tester) async {
      const office = GeoPoint(39.50, -0.42);
      await pumpApp(tester, trips: [trip], location: FakeLocation(LocationAccess.granted, office));
      await tester.pumpAndSettle();
      expect(find.text('Cerca de ti'), findsNothing);

      await Get.find<NearbyController>().onCardOpened(trip.directions.last);
      await Get.find<NearbyController>().locate(trip.directions);
      await tester.pump();

      expect(find.text('Lo sueles mirar aquí'), findsOneWidget);
      expect(tester.getTopLeft(route('Colón', 'Aragó')).dy, lessThan(tester.getTopLeft(route('Aragó', 'Colón')).dy));
    });
  });
}
