import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String fixture(String name) => File('test/fixtures/$name').readAsStringSync();

/// A fake API that answers `/v2/` from the fixtures in test/fixtures/
/// (real answers of 2026-11-25). Timetables are sent for whatever pair and date are asked.
class FakeApi {
  FakeApi({this.timetableFile = 'timetable_arago_colon.json'});

  static const url = 'https://api.example.com';
  static const token = 'secret';

  String timetableFile;

  /// Answer to `&route=fewest`; [timetableFile] when null.
  String? fewestFile;

  /// When set, `/v2/timetable` answers 404 with this `error` code.
  String? timetableError;

  /// When set, `/v2/incidents` lists one more notice with this title.
  String? extraIncident;

  /// Status that `POST /v2/suggestions` answers.
  int suggestionStatus = 201;

  /// Any request fails as if offline.
  bool down = false;

  final requests = <http.Request>[];

  late final http.Client client = MockClient((request) async {
    requests.add(request);
    if (down) throw const SocketException('offline');
    final path = request.url.path;
    if (path == '/v2/stations') return _json(fixture('stations.json'));
    if (path == '/v2/incidents') {
      final body = jsonDecode(fixture('incidents.json')) as Map<String, dynamic>;
      final extra = extraIncident;
      if (extra != null) {
        (body['incidents'] as List).add({'category': 'incidencia', 'priority': false, 'title': extra, 'lines': [1], 'url': ''});
      }
      return _json(jsonEncode(body));
    }
    if (path == '/v2/timetable') {
      final error = timetableError;
      if (error != null) return http.Response('{"error":"$error","message":"x"}', 404);
      final q = request.url.queryParameters;
      final file = q['route'] == 'fewest' ? (fewestFile ?? timetableFile) : timetableFile;
      final body = jsonDecode(fixture(file)) as Map<String, dynamic>
        ..['originId'] = int.parse(q['from']!)
        ..['destinationId'] = int.parse(q['to']!)
        ..['date'] = q['date'];
      return _json(jsonEncode(body));
    }
    if (path == '/v2/suggestions' && request.method == 'POST') {
      return http.Response(suggestionStatus == 201 ? '{"ok":true}' : '{"error":"x"}', suggestionStatus);
    }
    return http.Response('{"error":"not_found"}', 404);
  });

  static http.Response _json(String body) => http.Response.bytes(utf8.encode(body), 200);
}
