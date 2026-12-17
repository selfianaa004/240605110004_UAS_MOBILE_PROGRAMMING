import 'package:flutter/material.dart';
import 'screens/weather_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF65B5E9);
    const navy = Color(0xFF234A70);
    return MaterialApp(
      title: 'Weather Forecast',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
          primary: const Color(0xFF287FC0),
          surface: const Color(0xFFF4FAFF),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4FAFF),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF4FAFF),
          foregroundColor: navy,
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const WeatherPage(),
    );
  }
}
