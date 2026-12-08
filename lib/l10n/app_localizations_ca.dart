// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get retry => 'Tornar a intentar-ho';

  @override
  String get cancel => 'Cancel·lar';

  @override
  String get loadingTimetables => 'Carregant horaris…';

  @override
  String get timetablesFailed => 'No s\'han pogut carregar els horaris';

  @override
  String get noMoreTrainsToday => 'Hui no hi ha més trens';

  @override
  String get tomorrowTag => 'demà';

  @override
  String get offline => 'Sense connexió';

  @override
  String fromStation(String station) {
    return 'Des de $station';
  }

  @override
  String towardsStation(String station) {
    return 'Cap a $station';
  }

  @override
  String get tabHome => 'Inici';

  @override
  String get timetables => 'Horaris';

  @override
  String get incidents => 'Incidències';

  @override
  String get about => 'Quant a';

  @override
  String get addTrip => 'Afegir trajecte';

  @override
  String get highlightLearned => 'El sols mirar ací';

  @override
  String get highlightNear => 'Prop de tu';

  @override
  String get deleteTripText => 'S\'eliminaran els dos sentits del trajecte.';

  @override
  String get deleteTrip => 'Eliminar trajecte';

  @override
  String get locationPromptTitle => 'Destacar el trajecte segons on estigues';

  @override
  String get locationPromptText =>
      'Usa la teua ubicació aproximada per a posar primer la targeta que t\'interessa. La ubicació no ix del mòbil.';

  @override
  String get notNow => 'Ara no';

  @override
  String get enable => 'Activar';

  @override
  String get offlineNote => 'Sense connexió. Es mostren els horaris guardats.';

  @override
  String get emptyTitle => 'Encara no tens trajectes';

  @override
  String get emptyText =>
      'Guarda el teu viatge habitual i voràs els pròxims trens només obrir l\'app.';

  @override
  String get tripAlreadySaved => 'Este trajecte ja estava guardat';

  @override
  String get pickHomeTitle => 'Quina és la teua parada de casa?';

  @override
  String get pickHomeSubtitle => 'La usarà \"Porta\'m a casa\"';

  @override
  String homeSet(String station) {
    return 'Casa: $station';
  }

  @override
  String get addFavoriteTitle => 'Afegir estació favorita';

  @override
  String get favoriteAlreadySaved => 'Esta estació ja estava guardada';

  @override
  String get pickOriginTitle => 'Des d\'on ixes?';

  @override
  String get pickDestinationTitle => 'A on vas?';

  @override
  String get stopsFailed => 'No s\'ha pogut carregar la llista de parades';

  @override
  String get alreadyAtHome => 'Ja estàs en la teua parada de casa';

  @override
  String alreadyAt(String station) {
    return 'Ja estàs en $station';
  }

  @override
  String get turnOnLocation => 'Activa la ubicació del mòbil';

  @override
  String get allowLocation => 'Permet la ubicació en els ajustos del mòbil';

  @override
  String get locationFailed => 'No s\'ha pogut obtindre la teua ubicació';

  @override
  String get addStation => 'Afegir estació';

  @override
  String get goToStop => 'Anar a una parada';

  @override
  String get favoriteStations => 'Estacions favorites';

  @override
  String get takeMeHome => 'Porta\'m a casa';

  @override
  String get pickStopTitle => 'A quina parada vas?';

  @override
  String get fromNearestStop => 'Des de la parada més pròxima a tu';

  @override
  String get pickNearbyOriginTitle => 'Des de quina parada ixes?';

  @override
  String removeStation(String station) {
    return 'Llevar $station';
  }

  @override
  String get changeOrigin => 'Canviar l\'origen';

  @override
  String get changeHome => 'Canviar casa';

  @override
  String get seeWholeTimetable => 'Veure tot l\'horari';

  @override
  String get lookupTitle => 'Consultar horaris';

  @override
  String get origin => 'Origen';

  @override
  String get destination => 'Destí';

  @override
  String get swap => 'Intercanviar';

  @override
  String get seeTimetables => 'Veure horaris';

  @override
  String get chooseStation => 'Tria estació';

  @override
  String get searchStation => 'Buscar estació';

  @override
  String get stationsFailed =>
      'No s\'ha pogut carregar la llista d\'estacions.';

  @override
  String get noStationMatches => 'Cap estació coincideix.';

  @override
  String get chooseRoute => 'Triar ruta';

  @override
  String get removeFromHome => 'Llevar d\'Inici';

  @override
  String get saveToHome => 'Guardar en Inici';

  @override
  String get reverse => 'Canviar el sentit';

  @override
  String get today => 'Hui';

  @override
  String get tomorrow => 'Demà';

  @override
  String get otherDay => 'Un altre dia';

  @override
  String get pickDay => 'Tria un dia';

  @override
  String get noTrainsThisDay => 'No hi ha trens este dia.';

  @override
  String durationShort(int minutes) {
    return '$minutes min';
  }

  @override
  String tripMinutes(int minutes) {
    return 'Trajecte de $minutes min';
  }

  @override
  String trainsTowards(String destinations) {
    return 'Trens cap a $destinations';
  }

  @override
  String get timesFromThere => '. Les hores són d\'eixida des d\'allí.';

  @override
  String get withChange => 'Amb transbord.';

  @override
  String get tripRemovedFromHome => 'Trajecte llevat d\'Inici';

  @override
  String get tripSavedToHome => 'Trajecte guardat en Inici';

  @override
  String get routeFastest => 'Més ràpida';

  @override
  String get routeFewest => 'Menys transbords';

  @override
  String get transfer => 'Transbord';

  @override
  String walkStart(String station, int minutes) {
    return 'Ves a peu fins a $station, $minutes min';
  }

  @override
  String changeAt(String station) {
    return 'Transbord en $station';
  }

  @override
  String changeWalk(String from, String station, int minutes) {
    return 'Baixa en $from i ves a peu fins a $station, $minutes min';
  }

  @override
  String walkEnd(String station, int minutes) {
    return 'Baixa en $station i seguix a peu, $minutes min';
  }

  @override
  String get noticeNoRoute => 'Sense horaris per a este trajecte';

  @override
  String get noticeDateNotCovered => 'Horari encara no publicat per a este dia';

  @override
  String get noticesOverline => 'Avisos';

  @override
  String get source => 'Font: metrovalencia.es';

  @override
  String get loading => 'Carregant…';

  @override
  String get noData => 'Sense dades';

  @override
  String get incidentsFailed => 'No s\'han pogut carregar els avisos.';

  @override
  String get noticesUnavailable => 'Avisos no disponibles ara';

  @override
  String get noNotices => 'No hi ha avisos';

  @override
  String updatedAt(String time) {
    return 'Actualitzat a les $time';
  }

  @override
  String get seeOnMetrovalencia => 'Veure en metrovalencia.es';

  @override
  String get categoryIncident => 'Incidència';

  @override
  String get categoryWeather => 'Alerta meteorològica';

  @override
  String get categoryTraffic => 'Circulació';

  @override
  String get categoryEnvironment => 'Mediambiental';

  @override
  String get categorySpecialService => 'Servici especial';

  @override
  String get categoryOther => 'Avís';

  @override
  String version(String version) {
    return 'Versió $version';
  }

  @override
  String get unofficial => 'App no oficial.';

  @override
  String get napText =>
      'Dades del Punt d\'Accés Nacional de transport (NAP), tractades per esta app. Powered by MITRAMS';

  @override
  String feedUpdated(String date) {
    return 'Dades d\'horaris actualitzades el $date';
  }

  @override
  String get scheduledMayVary => 'Els horaris són programats i poden variar.';

  @override
  String get noticesFrom => 'Avisos de metrovalencia.es';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Idioma del mòbil';

  @override
  String get linkFailed => 'No s\'ha pogut obrir l\'enllaç';

  @override
  String get now => 'ara';

  @override
  String inMinutes(int minutes) {
    return 'en $minutes min';
  }

  @override
  String inHours(int hours) {
    return 'en $hours h';
  }

  @override
  String inHoursMinutes(int hours, int minutes) {
    return 'en $hours h $minutes min';
  }

  @override
  String get weekdays =>
      'dilluns,dimarts,dimecres,dijous,divendres,dissabte,diumenge';

  @override
  String get weekdaysShort => 'dl,dt,dc,dj,dv,ds,dg';

  @override
  String get monthsShort =>
      'gen,febr,març,abr,maig,juny,jul,ag,set,oct,nov,des';

  @override
  String dayLong(String weekday, int day, String month) {
    return '$weekday, $day $month';
  }
}
