import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/time_format.dart';
import '../models/day_timetable.dart';
import '../models/incident.dart';
import '../models/station.dart';

class MetroApiException implements Exception {
  MetroApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;

  /// The API's `error` field, for example `no_route` or `date_not_covered`.
  final String? code;

  /// The API has no timetable for this pair or date. Asking again does not help.
  bool get isNoTimetable => code == noRoute || code == dateNotCovered;

  static const noRoute = 'no_route';
  static const dateNotCovered = 'date_not_covered';

  @override
  String toString() => 'MetroApiException($statusCode, $code): $message';
}

/// Answer of `/v2/incidents`.
class IncidentsAnswer {
  const IncidentsAnswer({required this.ok, required this.items, this.readAt});

  /// False when the API's last read of metrovalencia.es failed.
  final bool ok;
  final List<Incident> items;

  /// Time of the API's last good read. Null before the first one.
  final DateTime? readAt;
}

/// Client for the timetable API. It is the app's only data source.
///
/// Base URL and token come in at build time:
/// `--dart-define-from-file=config/api.json` (`API_URL`, `API_TOKEN`).
/// Without them every call throws and the app has no data.
class MetroApi {
  MetroApi(this._client, {String? baseUrl, String? token, DateTime Function()? now})
      : _base = baseUrl ?? const String.fromEnvironment('API_URL'),
        _token = token ?? const String.fromEnvironment('API_TOKEN'),
        _now = now ?? DateTime.now;

  static const timeout = Duration(seconds: 10);

  final http.Client _client;
  final String _base;
  final String _token;
  final DateTime Function() _now;

  static String _isoDate(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';

  bool get enabled => _base.isNotEmpty && _token.isNotEmpty;

  /// All stations and the GTFS feed date they come from.
  Future<({List<Station> stations, String? feedDate})> fetchStations() async {
    final body = await _get('/v2/stations');
    try {
      final json = body as Map<String, dynamic>;
      return (
        stations: (json['stations'] as List).map((s) => Station.fromJson(s as Map<String, dynamic>)).toList(),
        feedDate: json['feedDate'] as String?,
      );
    } on TypeError {
      throw MetroApiException('Unexpected stations body');
    }
  }

  /// [originId] and [destinationId] are [Station.id] (GTFS ids). [route] is sent only when
  /// it is not the API's default ([RouteChoice.fastest]).
  Future<DayTimetable> fetchTimetable(
    int originId,
    int destinationId,
    DateTime date, {
    RouteChoice route = RouteChoice.fastest,
  }) async {
    final body = await _get('/v2/timetable', {
      'from': '$originId',
      'to': '$destinationId',
      'date': _isoDate(date),
      if (route != RouteChoice.fastest) 'route': route.name,
    });
    try {
      final json = body as Map<String, dynamic>;
      if (json['originId'] != originId || json['destinationId'] != destinationId || json['date'] != _isoDate(date)) {
        throw MetroApiException('Answer for another pair or date');
      }
      // Same fields as the cache entry, but the date is ISO and fetchedAt is missing.
      return DayTimetable.fromJson({
        ...json,
        'date': formatDateKey(date),
        'fetchedAt': _now().toIso8601String(),
      });
    } on TypeError {
      throw MetroApiException('Unexpected timetable body');
    } on FormatException {
      throw MetroApiException('Unexpected timetable body');
    }
  }

  Future<IncidentsAnswer> fetchIncidents() async {
    final body = await _get('/v2/incidents');
    try {
      final json = body as Map<String, dynamic>;
      final readAt = (json['fetchedAt'] as String?) ?? '';
      return IncidentsAnswer(
        ok: json['ok'] == true,
        items: ((json['incidents'] as List?) ?? const [])
            .map((i) => Incident.fromJson(i as Map<String, dynamic>))
            .toList(),
        readAt: readAt.isEmpty ? null : DateTime.tryParse(readAt)?.toLocal(),
      );
    } on TypeError {
      throw MetroApiException('Unexpected incidents body');
    }
  }

  /// Sends a message of the suggestion box. Sending the same one again is safe: the API
  /// stores it once. Status 429 means too many messages, 400 a field it does not accept.
  Future<void> sendSuggestion({
    required String name,
    required String email,
    required String text,
    required String appVersion,
  }) async {
    final body = jsonEncode({'name': name, 'email': email, 'text': text, 'appVersion': appVersion});
    await _send(
      '/v2/suggestions',
      null,
      (url, headers) => _client.post(url, headers: {...headers, 'Content-Type': 'application/json'}, body: body),
      expected: 201,
    );
  }

  Future<Object?> _get(String path, [Map<String, String>? query]) =>
      _send(path, query, (url, headers) => _client.get(url, headers: headers));

  Future<Object?> _send(
    String path,
    Map<String, String>? query,
    Future<http.Response> Function(Uri url, Map<String, String> headers) request, {
    int expected = 200,
  }) async {
    if (!enabled) throw MetroApiException('API not configured');
    final url = Uri.parse(_base).resolve(path).replace(queryParameters: query);
    final http.Response response;
    try {
      response = await request(url, {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      }).timeout(timeout);
    } catch (e) {
      throw MetroApiException('Network error: $e');
    }
    final Object? body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw MetroApiException('Invalid JSON', statusCode: response.statusCode);
    }
    if (response.statusCode != expected) {
      final code = body is Map<String, dynamic> ? body['error'] as String? : null;
      throw MetroApiException('HTTP ${response.statusCode}', statusCode: response.statusCode, code: code);
    }
    return body;
  }
}
