import '../l10n/l10n.dart';
import 'clock.dart';

String two(int n) => n.toString().padLeft(2, '0');

/// "08:05"
String formatTime(DateTime t) => '${two(t.hour)}:${two(t.minute)}';

/// "domingo, 25 oct"
String formatDayLong(DateTime d) =>
    l10n.dayLong(l10n.weekdays.split(',')[d.weekday - 1], d.day, l10n.monthsShort.split(',')[d.month - 1]);

/// "20261027", used in cache keys.
String formatDateKey(DateTime d) => '${d.year}${two(d.month)}${two(d.day)}';

DateTime parseDateKey(String key) =>
    DateTime(int.parse(key.substring(0, 4)), int.parse(key.substring(4, 6)), int.parse(key.substring(6, 8)));

/// "ahora", "en 4 min", "en 1 h 5 min" (in the app language)
String formatUntil(DateTime departure, DateTime now) {
  final seconds = departure.difference(now).inSeconds;
  if (seconds < 60) return l10n.now;
  final minutes = seconds ~/ 60;
  if (minutes < 60) return l10n.inMinutes(minutes);
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? l10n.inHours(hours) : l10n.inHoursMinutes(hours, rest);
}

/// True when [t] falls on a later calendar day than [now].
bool isAfterToday(DateTime t, DateTime now) => dateOnly(t).isAfter(dateOnly(now));

/// "sáb"
String formatWeekdayShort(DateTime d) => l10n.weekdaysShort.split(',')[d.weekday - 1];
