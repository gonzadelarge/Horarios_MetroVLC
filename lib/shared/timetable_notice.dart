import '../data/api/metro_api.dart';

/// Text for a timetable the API does not have, or null for any other error
/// (those mean "could not reach the API").
String? timetableNotice(Object error) {
  if (error is! MetroApiException) return null;
  return switch (error.code) {
    MetroApiException.noRoute => 'Sin horarios para este trayecto',
    MetroApiException.dateNotCovered => 'Horario aún no publicado para este día',
    _ => null,
  };
}
