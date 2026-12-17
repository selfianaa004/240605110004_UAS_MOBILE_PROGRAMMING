import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  static const _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  Future<Map<String, dynamic>> _getJson(double latitude, double longitude) async {
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m',
      'hourly': 'temperature_2m,precipitation_probability,weather_code',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset',
      'forecast_days': '7',
      'forecast_hours': '24',
      'timezone': 'auto',
    });

    final response = await http.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Server cuaca memberikan status ${response.statusCode}.');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Weather> fetchCurrent(double latitude, double longitude) async {
    return Weather.fromJson(await _getJson(latitude, longitude));
  }

  Future<List<HourlyForecast>> fetchHourly(double latitude, double longitude) async {
    final data = await _getJson(latitude, longitude);
    final hourly = data['hourly'] as Map<String, dynamic>;
    final times = hourly['time'] as List;
    final count = times.length < 24 ? times.length : 24;
    return List.generate(count, (i) => HourlyForecast.fromJson(hourly, i));
  }

  Future<List<DailyForecast>> fetchDaily(double latitude, double longitude) async {
    final data = await _getJson(latitude, longitude);
    final daily = data['daily'] as Map<String, dynamic>;
    final times = daily['time'] as List;
    return List.generate(times.length, (i) => DailyForecast.fromJson(daily, i));
  }
}
