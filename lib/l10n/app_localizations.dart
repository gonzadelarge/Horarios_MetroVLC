import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ca.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ca'),
    Locale('es'),
  ];

  /// Button after a failed download
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @loadingTimetables.
  ///
  /// In es, this message translates to:
  /// **'Cargando horarios…'**
  String get loadingTimetables;

  /// No description provided for @timetablesFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los horarios'**
  String get timetablesFailed;

  /// No description provided for @noMoreTrainsToday.
  ///
  /// In es, this message translates to:
  /// **'No hay más trenes hoy'**
  String get noMoreTrainsToday;

  /// Small tag next to a train time that is tomorrow
  ///
  /// In es, this message translates to:
  /// **'mañana'**
  String get tomorrowTag;

  /// No description provided for @offline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get offline;

  /// Under the station picker title
  ///
  /// In es, this message translates to:
  /// **'Desde {station}'**
  String fromStation(String station);

  /// Under the station picker title
  ///
  /// In es, this message translates to:
  /// **'Hacia {station}'**
  String towardsStation(String station);

  /// Bottom bar; also the home screen in other texts
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get tabHome;

  /// Bottom bar, day view title, section titles
  ///
  /// In es, this message translates to:
  /// **'Horarios'**
  String get timetables;

  /// Bottom bar and the incidents screen title
  ///
  /// In es, this message translates to:
  /// **'Incidencias'**
  String get incidents;

  /// No description provided for @about.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get about;

  /// No description provided for @addTrip.
  ///
  /// In es, this message translates to:
  /// **'Añadir trayecto'**
  String get addTrip;

  /// Card highlighted from a learned place
  ///
  /// In es, this message translates to:
  /// **'Lo sueles mirar aquí'**
  String get highlightLearned;

  /// Card highlighted because the user is near its station
  ///
  /// In es, this message translates to:
  /// **'Cerca de ti'**
  String get highlightNear;

  /// No description provided for @deleteTripText.
  ///
  /// In es, this message translates to:
  /// **'Se eliminarán los dos sentidos del trayecto.'**
  String get deleteTripText;

  /// No description provided for @deleteTrip.
  ///
  /// In es, this message translates to:
  /// **'Eliminar trayecto'**
  String get deleteTrip;

  /// No description provided for @locationPromptTitle.
  ///
  /// In es, this message translates to:
  /// **'Destacar el trayecto según dónde estés'**
  String get locationPromptTitle;

  /// No description provided for @locationPromptText.
  ///
  /// In es, this message translates to:
  /// **'Usa tu ubicación aproximada para poner primero la tarjeta que te interesa. La ubicación no sale del móvil.'**
  String get locationPromptText;

  /// No description provided for @notNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get notNow;

  /// No description provided for @enable.
  ///
  /// In es, this message translates to:
  /// **'Activar'**
  String get enable;

  /// No description provided for @offlineNote.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Se muestran los horarios guardados.'**
  String get offlineNote;

  /// No description provided for @emptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes trayectos'**
  String get emptyTitle;

  /// No description provided for @emptyText.
  ///
  /// In es, this message translates to:
  /// **'Guarda tu viaje habitual y verás los próximos trenes nada más abrir la app.'**
  String get emptyText;

  /// No description provided for @tripAlreadySaved.
  ///
  /// In es, this message translates to:
  /// **'Ese trayecto ya estaba guardado'**
  String get tripAlreadySaved;

  /// No description provided for @pickHomeTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuál es tu parada de casa?'**
  String get pickHomeTitle;

  /// No description provided for @pickHomeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'La usará \"Llévame a casa\"'**
  String get pickHomeSubtitle;

  /// No description provided for @homeSet.
  ///
  /// In es, this message translates to:
  /// **'Casa: {station}'**
  String homeSet(String station);

  /// No description provided for @addFavoriteTitle.
  ///
  /// In es, this message translates to:
  /// **'Añadir estación favorita'**
  String get addFavoriteTitle;

  /// No description provided for @favoriteAlreadySaved.
  ///
  /// In es, this message translates to:
  /// **'Esa estación ya estaba guardada'**
  String get favoriteAlreadySaved;

  /// No description provided for @pickOriginTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Desde dónde sales?'**
  String get pickOriginTitle;

  /// No description provided for @pickDestinationTitle.
  ///
  /// In es, this message translates to:
  /// **'¿A dónde vas?'**
  String get pickDestinationTitle;

  /// No description provided for @stopsFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la lista de paradas'**
  String get stopsFailed;

  /// No description provided for @alreadyAtHome.
  ///
  /// In es, this message translates to:
  /// **'Ya estás en tu parada de casa'**
  String get alreadyAtHome;

  /// No description provided for @alreadyAt.
  ///
  /// In es, this message translates to:
  /// **'Ya estás en {station}'**
  String alreadyAt(String station);

  /// No description provided for @turnOnLocation.
  ///
  /// In es, this message translates to:
  /// **'Activa la ubicación del móvil'**
  String get turnOnLocation;

  /// No description provided for @allowLocation.
  ///
  /// In es, this message translates to:
  /// **'Permite la ubicación en los ajustes del móvil'**
  String get allowLocation;

  /// No description provided for @locationFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo obtener tu ubicación'**
  String get locationFailed;

  /// No description provided for @addStation.
  ///
  /// In es, this message translates to:
  /// **'Añadir estación'**
  String get addStation;

  /// No description provided for @goToStop.
  ///
  /// In es, this message translates to:
  /// **'Ir a una parada'**
  String get goToStop;

  /// No description provided for @favoriteStations.
  ///
  /// In es, this message translates to:
  /// **'Estaciones favoritas'**
  String get favoriteStations;

  /// No description provided for @takeMeHome.
  ///
  /// In es, this message translates to:
  /// **'Llévame a casa'**
  String get takeMeHome;

  /// No description provided for @pickStopTitle.
  ///
  /// In es, this message translates to:
  /// **'¿A qué parada vas?'**
  String get pickStopTitle;

  /// No description provided for @fromNearestStop.
  ///
  /// In es, this message translates to:
  /// **'Desde la parada más cercana a ti'**
  String get fromNearestStop;

  /// No description provided for @pickNearbyOriginTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Desde qué parada sales?'**
  String get pickNearbyOriginTitle;

  /// Tooltip of a favourite station
  ///
  /// In es, this message translates to:
  /// **'Quitar {station}'**
  String removeStation(String station);

  /// No description provided for @changeOrigin.
  ///
  /// In es, this message translates to:
  /// **'Cambiar origen'**
  String get changeOrigin;

  /// No description provided for @changeHome.
  ///
  /// In es, this message translates to:
  /// **'Cambiar casa'**
  String get changeHome;

  /// No description provided for @seeWholeTimetable.
  ///
  /// In es, this message translates to:
  /// **'Ver todo el horario'**
  String get seeWholeTimetable;

  /// No description provided for @lookupTitle.
  ///
  /// In es, this message translates to:
  /// **'Consultar horarios'**
  String get lookupTitle;

  /// No description provided for @origin.
  ///
  /// In es, this message translates to:
  /// **'Origen'**
  String get origin;

  /// No description provided for @destination.
  ///
  /// In es, this message translates to:
  /// **'Destino'**
  String get destination;

  /// No description provided for @swap.
  ///
  /// In es, this message translates to:
  /// **'Intercambiar'**
  String get swap;

  /// No description provided for @seeTimetables.
  ///
  /// In es, this message translates to:
  /// **'Ver horarios'**
  String get seeTimetables;

  /// No description provided for @chooseStation.
  ///
  /// In es, this message translates to:
  /// **'Elige estación'**
  String get chooseStation;

  /// No description provided for @searchStation.
  ///
  /// In es, this message translates to:
  /// **'Buscar estación'**
  String get searchStation;

  /// No description provided for @stationsFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la lista de estaciones.'**
  String get stationsFailed;

  /// No description provided for @noStationMatches.
  ///
  /// In es, this message translates to:
  /// **'Ninguna estación coincide.'**
  String get noStationMatches;

  /// No description provided for @chooseRoute.
  ///
  /// In es, this message translates to:
  /// **'Elegir ruta'**
  String get chooseRoute;

  /// No description provided for @removeFromHome.
  ///
  /// In es, this message translates to:
  /// **'Quitar de Inicio'**
  String get removeFromHome;

  /// No description provided for @saveToHome.
  ///
  /// In es, this message translates to:
  /// **'Guardar en Inicio'**
  String get saveToHome;

  /// No description provided for @reverse.
  ///
  /// In es, this message translates to:
  /// **'Cambiar sentido'**
  String get reverse;

  /// No description provided for @today.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In es, this message translates to:
  /// **'Mañana'**
  String get tomorrow;

  /// No description provided for @otherDay.
  ///
  /// In es, this message translates to:
  /// **'Otro día'**
  String get otherDay;

  /// No description provided for @pickDay.
  ///
  /// In es, this message translates to:
  /// **'Elige un día'**
  String get pickDay;

  /// No description provided for @noTrainsThisDay.
  ///
  /// In es, this message translates to:
  /// **'No hay trenes este día.'**
  String get noTrainsThisDay;

  /// Trip duration on the home cards, next to a clock icon
  ///
  /// In es, this message translates to:
  /// **'{minutes} min'**
  String durationShort(int minutes);

  /// No description provided for @tripMinutes.
  ///
  /// In es, this message translates to:
  /// **'Trayecto {minutes} min'**
  String tripMinutes(int minutes);

  /// No description provided for @trainsTowards.
  ///
  /// In es, this message translates to:
  /// **'Trenes hacia {destinations}'**
  String trainsTowards(String destinations);

  /// Follows the walk to the first station
  ///
  /// In es, this message translates to:
  /// **'. Las horas son de salida desde allí.'**
  String get timesFromThere;

  /// No description provided for @withChange.
  ///
  /// In es, this message translates to:
  /// **'Con transbordo.'**
  String get withChange;

  /// No description provided for @tripRemovedFromHome.
  ///
  /// In es, this message translates to:
  /// **'Trayecto quitado de Inicio'**
  String get tripRemovedFromHome;

  /// No description provided for @tripSavedToHome.
  ///
  /// In es, this message translates to:
  /// **'Trayecto guardado en Inicio'**
  String get tripSavedToHome;

  /// Route choice
  ///
  /// In es, this message translates to:
  /// **'Más rápida'**
  String get routeFastest;

  /// Route choice
  ///
  /// In es, this message translates to:
  /// **'Menos transbordos'**
  String get routeFewest;

  /// No description provided for @transfer.
  ///
  /// In es, this message translates to:
  /// **'Transbordo'**
  String get transfer;

  /// The station name is shown in bold
  ///
  /// In es, this message translates to:
  /// **'Ve a pie hasta {station}, {minutes} min'**
  String walkStart(String station, int minutes);

  /// The station name is shown in bold
  ///
  /// In es, this message translates to:
  /// **'Transbordo en {station}'**
  String changeAt(String station);

  /// Both station names are shown in bold
  ///
  /// In es, this message translates to:
  /// **'Baja en {from} y ve a pie a {station}, {minutes} min'**
  String changeWalk(String from, String station, int minutes);

  /// The station name is shown in bold
  ///
  /// In es, this message translates to:
  /// **'Baja en {station} y sigue a pie, {minutes} min'**
  String walkEnd(String station, int minutes);

  /// No description provided for @noticeNoRoute.
  ///
  /// In es, this message translates to:
  /// **'Sin horarios para este trayecto'**
  String get noticeNoRoute;

  /// No description provided for @noticeDateNotCovered.
  ///
  /// In es, this message translates to:
  /// **'Horario aún no publicado para este día'**
  String get noticeDateNotCovered;

  /// No description provided for @noticesOverline.
  ///
  /// In es, this message translates to:
  /// **'Avisos'**
  String get noticesOverline;

  /// No description provided for @source.
  ///
  /// In es, this message translates to:
  /// **'Fuente: metrovalencia.es'**
  String get source;

  /// No description provided for @loading.
  ///
  /// In es, this message translates to:
  /// **'Cargando…'**
  String get loading;

  /// No description provided for @noData.
  ///
  /// In es, this message translates to:
  /// **'Sin datos'**
  String get noData;

  /// No description provided for @incidentsFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los avisos.'**
  String get incidentsFailed;

  /// No description provided for @noticesUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Avisos no disponibles ahora'**
  String get noticesUnavailable;

  /// No description provided for @noNotices.
  ///
  /// In es, this message translates to:
  /// **'No hay avisos'**
  String get noNotices;

  /// No description provided for @updatedAt.
  ///
  /// In es, this message translates to:
  /// **'Actualizado a las {time}'**
  String updatedAt(String time);

  /// No description provided for @seeOnMetrovalencia.
  ///
  /// In es, this message translates to:
  /// **'Ver en metrovalencia.es'**
  String get seeOnMetrovalencia;

  /// No description provided for @categoryIncident.
  ///
  /// In es, this message translates to:
  /// **'Incidencia'**
  String get categoryIncident;

  /// No description provided for @categoryWeather.
  ///
  /// In es, this message translates to:
  /// **'Alerta meteorológica'**
  String get categoryWeather;

  /// No description provided for @categoryTraffic.
  ///
  /// In es, this message translates to:
  /// **'Circulación'**
  String get categoryTraffic;

  /// No description provided for @categoryEnvironment.
  ///
  /// In es, this message translates to:
  /// **'Medioambiental'**
  String get categoryEnvironment;

  /// No description provided for @categorySpecialService.
  ///
  /// In es, this message translates to:
  /// **'Servicio especial'**
  String get categorySpecialService;

  /// A notice without a category
  ///
  /// In es, this message translates to:
  /// **'Aviso'**
  String get categoryOther;

  /// No description provided for @version.
  ///
  /// In es, this message translates to:
  /// **'Versión {version}'**
  String version(String version);

  /// No description provided for @unofficial.
  ///
  /// In es, this message translates to:
  /// **'App no oficial.'**
  String get unofficial;

  /// NAP licence attribution
  ///
  /// In es, this message translates to:
  /// **'Datos del Punto de Acceso Nacional de transporte (NAP), tratados por esta app. Powered by MITRAMS'**
  String get napText;

  /// No description provided for @feedUpdated.
  ///
  /// In es, this message translates to:
  /// **'Datos de horarios actualizados el {date}'**
  String feedUpdated(String date);

  /// No description provided for @scheduledMayVary.
  ///
  /// In es, this message translates to:
  /// **'Los horarios son programados y pueden variar.'**
  String get scheduledMayVary;

  /// No description provided for @noticesFrom.
  ///
  /// In es, this message translates to:
  /// **'Avisos de metrovalencia.es'**
  String get noticesFrom;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// Follow the phone language
  ///
  /// In es, this message translates to:
  /// **'Idioma del móvil'**
  String get languageSystem;

  /// No description provided for @linkFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el enlace'**
  String get linkFailed;

  /// A train leaving in less than a minute
  ///
  /// In es, this message translates to:
  /// **'ahora'**
  String get now;

  /// No description provided for @inMinutes.
  ///
  /// In es, this message translates to:
  /// **'en {minutes} min'**
  String inMinutes(int minutes);

  /// No description provided for @inHours.
  ///
  /// In es, this message translates to:
  /// **'en {hours} h'**
  String inHours(int hours);

  /// No description provided for @inHoursMinutes.
  ///
  /// In es, this message translates to:
  /// **'en {hours} h {minutes} min'**
  String inHoursMinutes(int hours, int minutes);

  /// Monday first, comma separated
  ///
  /// In es, this message translates to:
  /// **'lunes,martes,miércoles,jueves,viernes,sábado,domingo'**
  String get weekdays;

  /// Monday first, comma separated
  ///
  /// In es, this message translates to:
  /// **'lun,mar,mié,jue,vie,sáb,dom'**
  String get weekdaysShort;

  /// January first, comma separated
  ///
  /// In es, this message translates to:
  /// **'ene,feb,mar,abr,may,jun,jul,ago,sep,oct,nov,dic'**
  String get monthsShort;

  /// "domingo, 25 oct"
  ///
  /// In es, this message translates to:
  /// **'{weekday}, {day} {month}'**
  String dayLong(String weekday, int day, String month);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ca', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ca':
      return AppLocalizationsCa();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
