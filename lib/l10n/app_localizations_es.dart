// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get retry => 'Reintentar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get loadingTimetables => 'Cargando horarios…';

  @override
  String get timetablesFailed => 'No se pudieron cargar los horarios';

  @override
  String get noMoreTrainsToday => 'No hay más trenes hoy';

  @override
  String get tomorrowTag => 'mañana';

  @override
  String get offline => 'Sin conexión';

  @override
  String fromStation(String station) {
    return 'Desde $station';
  }

  @override
  String towardsStation(String station) {
    return 'Hacia $station';
  }

  @override
  String get tabHome => 'Inicio';

  @override
  String get timetables => 'Horarios';

  @override
  String get incidents => 'Incidencias';

  @override
  String get about => 'Acerca de';

  @override
  String get addTrip => 'Añadir trayecto';

  @override
  String get highlightLearned => 'Lo sueles mirar aquí';

  @override
  String get highlightNear => 'Cerca de ti';

  @override
  String get deleteTripText => 'Se eliminarán los dos sentidos del trayecto.';

  @override
  String get deleteTrip => 'Eliminar trayecto';

  @override
  String get locationPromptTitle => 'Destacar el trayecto según dónde estés';

  @override
  String get locationPromptText =>
      'Usa tu ubicación aproximada para poner primero la tarjeta que te interesa. La ubicación no sale del móvil.';

  @override
  String get notNow => 'Ahora no';

  @override
  String get enable => 'Activar';

  @override
  String get offlineNote => 'Sin conexión. Se muestran los horarios guardados.';

  @override
  String get emptyTitle => 'Aún no tienes trayectos';

  @override
  String get emptyText =>
      'Guarda tu viaje habitual y verás los próximos trenes nada más abrir la app.';

  @override
  String get tripAlreadySaved => 'Ese trayecto ya estaba guardado';

  @override
  String get pickHomeTitle => '¿Cuál es tu parada de casa?';

  @override
  String get pickHomeSubtitle => 'La usará \"Llévame a casa\"';

  @override
  String homeSet(String station) {
    return 'Casa: $station';
  }

  @override
  String get addFavoriteTitle => 'Añadir estación favorita';

  @override
  String get favoriteAlreadySaved => 'Esa estación ya estaba guardada';

  @override
  String get pickOriginTitle => '¿Desde dónde sales?';

  @override
  String get pickDestinationTitle => '¿A dónde vas?';

  @override
  String get stopsFailed => 'No se pudo cargar la lista de paradas';

  @override
  String get alreadyAtHome => 'Ya estás en tu parada de casa';

  @override
  String alreadyAt(String station) {
    return 'Ya estás en $station';
  }

  @override
  String get turnOnLocation => 'Activa la ubicación del móvil';

  @override
  String get allowLocation => 'Permite la ubicación en los ajustes del móvil';

  @override
  String get locationFailed => 'No se pudo obtener tu ubicación';

  @override
  String get addStation => 'Añadir estación';

  @override
  String get goToStop => 'Ir a una parada';

  @override
  String get favoriteStations => 'Estaciones favoritas';

  @override
  String get takeMeHome => 'Llévame a casa';

  @override
  String get pickStopTitle => '¿A qué parada vas?';

  @override
  String get fromNearestStop => 'Desde la parada más cercana a ti';

  @override
  String get pickNearbyOriginTitle => '¿Desde qué parada sales?';

  @override
  String removeStation(String station) {
    return 'Quitar $station';
  }

  @override
  String get changeOrigin => 'Cambiar origen';

  @override
  String get changeHome => 'Cambiar casa';

  @override
  String get seeWholeTimetable => 'Ver todo el horario';

  @override
  String get lookupTitle => 'Consultar horarios';

  @override
  String get origin => 'Origen';

  @override
  String get destination => 'Destino';

  @override
  String get swap => 'Intercambiar';

  @override
  String get seeTimetables => 'Ver horarios';

  @override
  String get chooseStation => 'Elige estación';

  @override
  String get searchStation => 'Buscar estación';

  @override
  String get stationsFailed => 'No se pudo cargar la lista de estaciones.';

  @override
  String get noStationMatches => 'Ninguna estación coincide.';

  @override
  String get chooseRoute => 'Elegir ruta';

  @override
  String get removeFromHome => 'Quitar de Inicio';

  @override
  String get saveToHome => 'Guardar en Inicio';

  @override
  String get reverse => 'Cambiar sentido';

  @override
  String get today => 'Hoy';

  @override
  String get tomorrow => 'Mañana';

  @override
  String get otherDay => 'Otro día';

  @override
  String get pickDay => 'Elige un día';

  @override
  String get noTrainsThisDay => 'No hay trenes este día.';

  @override
  String durationShort(int minutes) {
    return '$minutes min';
  }

  @override
  String tripMinutes(int minutes) {
    return 'Trayecto $minutes min';
  }

  @override
  String trainsTowards(String destinations) {
    return 'Trenes hacia $destinations';
  }

  @override
  String get timesFromThere => '. Las horas son de salida desde allí.';

  @override
  String get withChange => 'Con transbordo.';

  @override
  String get tripRemovedFromHome => 'Trayecto quitado de Inicio';

  @override
  String get tripSavedToHome => 'Trayecto guardado en Inicio';

  @override
  String get routeFastest => 'Más rápida';

  @override
  String get routeFewest => 'Menos transbordos';

  @override
  String get transfer => 'Transbordo';

  @override
  String walkStart(String station, int minutes) {
    return 'Ve a pie hasta $station, $minutes min';
  }

  @override
  String changeAt(String station) {
    return 'Transbordo en $station';
  }

  @override
  String changeWalk(String from, String station, int minutes) {
    return 'Baja en $from y ve a pie a $station, $minutes min';
  }

  @override
  String walkEnd(String station, int minutes) {
    return 'Baja en $station y sigue a pie, $minutes min';
  }

  @override
  String get noticeNoRoute => 'Sin horarios para este trayecto';

  @override
  String get noticeDateNotCovered => 'Horario aún no publicado para este día';

  @override
  String get noticesOverline => 'Avisos';

  @override
  String get source => 'Fuente: metrovalencia.es';

  @override
  String get loading => 'Cargando…';

  @override
  String get noData => 'Sin datos';

  @override
  String get incidentsFailed => 'No se pudieron cargar los avisos.';

  @override
  String get noticesUnavailable => 'Avisos no disponibles ahora';

  @override
  String get noNotices => 'No hay avisos';

  @override
  String updatedAt(String time) {
    return 'Actualizado a las $time';
  }

  @override
  String get seeOnMetrovalencia => 'Ver en metrovalencia.es';

  @override
  String get categoryIncident => 'Incidencia';

  @override
  String get categoryWeather => 'Alerta meteorológica';

  @override
  String get categoryTraffic => 'Circulación';

  @override
  String get categoryEnvironment => 'Medioambiental';

  @override
  String get categorySpecialService => 'Servicio especial';

  @override
  String get categoryOther => 'Aviso';

  @override
  String version(String version) {
    return 'Versión $version';
  }

  @override
  String get unofficial => 'App no oficial.';

  @override
  String get napText =>
      'Datos del Punto de Acceso Nacional de transporte (NAP), tratados por esta app. Powered by MITRAMS';

  @override
  String feedUpdated(String date) {
    return 'Datos de horarios actualizados el $date';
  }

  @override
  String get scheduledMayVary =>
      'Los horarios son programados y pueden variar.';

  @override
  String get noticesFrom => 'Avisos de metrovalencia.es';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Idioma del móvil';

  @override
  String get linkFailed => 'No se pudo abrir el enlace';

  @override
  String get now => 'ahora';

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
  String get weekdays => 'lunes,martes,miércoles,jueves,viernes,sábado,domingo';

  @override
  String get weekdaysShort => 'lun,mar,mié,jue,vie,sáb,dom';

  @override
  String get monthsShort => 'ene,feb,mar,abr,may,jun,jul,ago,sep,oct,nov,dic';

  @override
  String dayLong(String weekday, int day, String month) {
    return '$weekday, $day $month';
  }
}
