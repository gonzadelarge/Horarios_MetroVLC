import '../data/api/metro_api.dart';
import '../l10n/l10n.dart';

/// A timetable the API does not have. Kept as a value, not as text, so a screen
/// shows it in the language of the moment.
enum TimetableNotice {
  noRoute,
  dateNotCovered;

  /// The notice for [error], or null for any other error (those mean "could not
  /// reach the API").
  static TimetableNotice? of(Object error) {
    if (error is! MetroApiException) return null;
    return switch (error.code) {
      MetroApiException.noRoute => noRoute,
      MetroApiException.dateNotCovered => dateNotCovered,
      _ => null,
    };
  }

  /// "Sin horarios para este trayecto".
  String get text => switch (this) {
        noRoute => l10n.noticeNoRoute,
        dateNotCovered => l10n.noticeDateNotCovered,
      };
}
