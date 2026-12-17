class Weather {
  final double temperature;
  final int humidity;
  final int weatherCode;
  final double windSpeed;
  final String time;
  final double? apparentTemperature;

  const Weather({
    required this.temperature,
    required this.humidity,
    required this.weatherCode,
    required this.windSpeed,
    required this.time,
    this.apparentTemperature,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return Weather(
      temperature: (current['temperature_2m'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).toInt(),
      weatherCode: (current['weather_code'] as num).toInt(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      time: current['time'] as String,
      apparentTemperature:
          (current['apparent_temperature'] as num?)?.toDouble(),
    );
  }

  String get weatherDescription => describeWeatherCode(weatherCode);

  static String describeWeatherCode(int code) {
    if (code == 0) return 'Cerah';
    if (code == 1) return 'Cerah berawan';
    if (code == 2) return 'Berawan sebagian';
    if (code == 3) return 'Mendung';
    if ([45, 48].contains(code)) return 'Berkabut';
    if ([51, 53, 55, 56, 57].contains(code)) return 'Gerimis';
    if ([61, 63, 65, 66, 67, 80, 81, 82].contains(code)) return 'Hujan';
    if ([71, 73, 75, 77, 85, 86].contains(code)) return 'Bersalju';
    if ([95, 96, 99].contains(code)) return 'Badai petir';
    return 'Kondisi cuaca tidak diketahui';
  }
}

class HourlyForecast {
  final String time;
  final double temperature;
  final int weatherCode;
  final int rainProbability;

  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.weatherCode,
    required this.rainProbability,
  });

  factory HourlyForecast.fromJson(Map<String, dynamic> json, int index) {
    return HourlyForecast(
      time: (json['time'] as List)[index] as String,
      temperature: ((json['temperature_2m'] as List)[index] as num).toDouble(),
      weatherCode: ((json['weather_code'] as List)[index] as num).toInt(),
      rainProbability:
          ((json['precipitation_probability'] as List)[index] as num?)?.toInt() ?? 0,
    );
  }
}

class DailyForecast {
  final String date;
  final double maxTemperature;
  final double minTemperature;
  final int weatherCode;
  final int rainProbability;
  final String sunrise;
  final String sunset;

  const DailyForecast({
    required this.date,
    required this.maxTemperature,
    required this.minTemperature,
    required this.weatherCode,
    required this.rainProbability,
    required this.sunrise,
    required this.sunset,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json, int index) {
    final sunriseList = json['sunrise'] as List;
    final sunsetList = json['sunset'] as List;
    return DailyForecast(
      date: (json['time'] as List)[index] as String,
      maxTemperature:
          ((json['temperature_2m_max'] as List)[index] as num).toDouble(),
      minTemperature:
          ((json['temperature_2m_min'] as List)[index] as num).toDouble(),
      weatherCode: ((json['weather_code'] as List)[index] as num).toInt(),
      rainProbability:
          ((json['precipitation_probability_max'] as List)[index] as num?)?.toInt() ?? 0,
      sunrise: sunriseList[index] as String,
      sunset: sunsetList[index] as String,
    );
  }
}
