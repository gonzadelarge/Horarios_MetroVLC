import '../../l10n/l10n.dart';

/// A service notice from metrovalencia.es, read by the API.
class Incident {
  const Incident({
    required this.category,
    required this.priority,
    required this.title,
    required this.lines,
    this.url = '',
  });

  /// The site's category, for example `incidencia` or `servicio_especial`.
  final String category;

  /// From the site's priority block. The API sends these first.
  final bool priority;
  final String title;

  /// Public line numbers, 4 for L4.
  final List<int> lines;

  /// The notice's own link, "" when it has none.
  final String url;

  /// Tells one notice from another, to know which ones the user has seen.
  String get seenKey => '$category|$title';

  /// "Incidencia", "Servicio especial". Unknown categories are written out as they come.
  /// In the app language.
  String get categoryLabel {
    final known = switch (category) {
      'incidencia' => l10n.categoryIncident,
      'alerta_meteorologica' => l10n.categoryWeather,
      'circulacion' => l10n.categoryTraffic,
      'medioambiental' => l10n.categoryEnvironment,
      'servicio_especial' => l10n.categorySpecialService,
      _ => null,
    };
    if (known != null) return known;
    final words = category.replaceAll('_', ' ').trim();
    return words.isEmpty ? l10n.categoryOther : '${words[0].toUpperCase()}${words.substring(1)}';
  }

  /// Same shape in `/v2/incidents` and in the cache.
  factory Incident.fromJson(Map<String, dynamic> json) => Incident(
        category: (json['category'] as String?) ?? '',
        priority: json['priority'] == true,
        title: ((json['title'] as String?) ?? '').trim(),
        lines: ((json['lines'] as List?) ?? const []).map((l) => (l as num).toInt()).toList(),
        url: (json['url'] as String?) ?? '',
      );

  Map<String, dynamic> toJson() => {
        'category': category,
        'priority': priority,
        'title': title,
        'lines': lines,
        'url': url,
      };
}
