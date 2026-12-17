import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class WeatherNotificationService {
  WeatherNotificationService._();
  static final WeatherNotificationService instance = WeatherNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _shownThisSession = false;

  Future<void> initialize() async {
    if (_initialized) return;
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings);
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    _initialized = true;
  }

  Future<void> checkRainForecast({
    required String locationName,
    required int highestRainProbability,
  }) async {
    await initialize();
    if (_shownThisSession || highestRainProbability < 70) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'weather_rain_alerts',
        'Peringatan Cuaca',
        channelDescription: 'Peringatan ketika peluang hujan tinggi.',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
    );

    await _plugin.show(
      1001,
      'Peringatan Cuaca Hujan',
      'Peluang hujan di $locationName cukup tinggi '
          '($highestRainProbability%). Periksa prakiraan cuaca sebelum bepergian.',
      details,
    );
    _shownThisSession = true;
  }
}
