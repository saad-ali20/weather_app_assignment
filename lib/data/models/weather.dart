class Weather {
  final String cityName;
  final String country;
  final double tempC;
  final String conditionText;
  final String conditionIcon;
  final double windKph;
  final int humidity;
  final double feelsLikeC;
  final double pressureMb;
  final double visibilityKm;
  final double uv;
  final String lastUpdated;

  Weather({
    required this.cityName,
    required this.country,
    required this.tempC,
    required this.conditionText,
    required this.conditionIcon,
    required this.windKph,
    required this.humidity,
    required this.feelsLikeC,
    required this.pressureMb,
    required this.visibilityKm,
    required this.uv,
    required this.lastUpdated,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>;
    final current = json['current'] as Map<String, dynamic>;
    final condition = current['condition'] as Map<String, dynamic>;

    return Weather(
      cityName: location['name'] as String,
      country: location['country'] as String,
      tempC: (current['temp_c'] as num).toDouble(),
      conditionText: condition['text'] as String,
      conditionIcon: condition['icon'] as String,
      windKph: (current['wind_kph'] as num).toDouble(),
      humidity: (current['humidity'] as num).toInt(),
      feelsLikeC: (current['feelslike_c'] as num).toDouble(),
      pressureMb: (current['pressure_mb'] as num).toDouble(),
      visibilityKm: (current['vis_km'] as num).toDouble(),
      uv: (current['uv'] as num).toDouble(),
      lastUpdated: current['last_updated'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'location': {
        'name': cityName,
        'country': country,
      },
      'current': {
        'temp_c': tempC,
        'condition': {
          'text': conditionText,
          'icon': conditionIcon,
        },
        'wind_kph': windKph,
        'humidity': humidity,
        'feelslike_c': feelsLikeC,
        'pressure_mb': pressureMb,
        'vis_km': visibilityKm,
        'uv': uv,
        'last_updated': lastUpdated,
      }
    };
  }
}
