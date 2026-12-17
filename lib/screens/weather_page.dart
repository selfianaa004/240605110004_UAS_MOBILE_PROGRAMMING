import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import '../services/weather_notification_service.dart';

const Color _sky = Color(0xFF78BCEB);
const Color _deepBlue = Color(0xFF287FC0);
const Color _navy = Color(0xFF234A70);
const Color _pale = Color(0xFFF4FAFF);
const Color _muted = Color(0xFF7890A5);

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final WeatherService _service = WeatherService();
  final TextEditingController _cityController = TextEditingController();

  double _latitude = -6.221441;
  double _longitude = 106.78094;
  String _locationName = 'Jakarta, Indonesia';
  bool _loadingLocation = false;
  late Future<Weather> _weatherFuture;
  late Future<List<HourlyForecast>> _hourlyFuture;
  late Future<List<DailyForecast>> _dailyFuture;

  @override
  void initState() {
    super.initState();
    _setForecastFutures();
    _weatherFuture = _service.fetchCurrent(_latitude, _longitude);
    _checkRainAlert();
    _useDeviceLocation(showMessage: false);
  }

  void _setForecastFutures() {
    _hourlyFuture = _service.fetchHourly(_latitude, _longitude);
    _dailyFuture = _service.fetchDaily(_latitude, _longitude);
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _checkRainAlert() async {
    try {
      final forecast = await _service.fetchHourly(_latitude, _longitude);
      if (forecast.isEmpty) return;
      final highest = forecast
          .map((item) => item.rainProbability)
          .reduce((a, b) => a > b ? a : b);
      await WeatherNotificationService.instance.checkRainForecast(
        locationName: _locationName,
        highestRainProbability: highest,
      );
    } catch (_) {
      // Notifikasi tidak mengganggu tampilan jika API/izin tidak tersedia.
    }
  }

  Future<void> _loadWeather() async {
    setState(() {
      _weatherFuture = _service.fetchCurrent(_latitude, _longitude);
      _setForecastFutures();
    });
    try {
      await _weatherFuture;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  Future<void> _useDeviceLocation({bool showMessage = true}) async {
    if (mounted) setState(() => _loadingLocation = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) throw Exception('Aktifkan layanan lokasi/GPS perangkat.');

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi belum diberikan.');
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi ditolak permanen. Aktifkan melalui Pengaturan aplikasi.');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 20),
        ),
      );

      String placeName = 'Lokasi saat ini';
      try {
        final marks = await placemarkFromCoordinates(position.latitude, position.longitude);
        if (marks.isNotEmpty) {
          final p = marks.first;
          final parts = [p.subAdministrativeArea, p.administrativeArea]
              .where((e) => e != null && e.trim().isNotEmpty)
              .toSet()
              .toList();
          if (parts.isNotEmpty) placeName = '${parts.join(', ')}, Indonesia';
        }
      } catch (_) {}

      if (!mounted) return;
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _locationName = placeName;
        _weatherFuture = _service.fetchCurrent(_latitude, _longitude);
        _setForecastFutures();
      });
      _checkRainAlert();
      if (showMessage) _message('Lokasi berhasil diperbarui.');
    } catch (e) {
      if (showMessage) _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  Future<void> _searchCity() async {
    final city = _cityController.text.trim();
    if (city.isEmpty) {
      _message('Masukkan nama kota terlebih dahulu.');
      return;
    }
    setState(() => _loadingLocation = true);
    try {
      final locations = await locationFromAddress(city);
      if (locations.isEmpty) throw Exception('Lokasi tidak ditemukan.');
      final result = locations.first;
      String label = city;
      try {
        final marks = await placemarkFromCoordinates(result.latitude, result.longitude);
        if (marks.isNotEmpty) {
          final p = marks.first;
          label = [
            p.locality ?? p.subAdministrativeArea ?? city,
            p.administrativeArea,
            p.country,
          ].where((e) => e != null && e!.isNotEmpty).join(', ');
        }
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _latitude = result.latitude;
        _longitude = result.longitude;
        _locationName = label;
        _weatherFuture = _service.fetchCurrent(_latitude, _longitude);
        _setForecastFutures();
      });
      _checkRainAlert();
      _cityController.clear();
      FocusScope.of(context).unfocus();
    } catch (_) {
      _message('Lokasi tidak ditemukan. Coba nama kota yang lebih lengkap.');
    } finally {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  void _openForecast() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ForecastPage(
          latitude: _latitude,
          longitude: _longitude,
          locationName: _locationName,
          service: _service,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pale,
      body: FutureBuilder<Weather>(
        future: _weatherFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const _LoadingScreen();
          }
          if (snapshot.hasError) {
            return _ErrorView(
              message: 'Data cuaca gagal dimuat. Periksa koneksi internet dan coba lagi.',
              onRetry: _loadWeather,
            );
          }
          if (!snapshot.hasData) return const _LoadingScreen();
          final weather = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _loadWeather,
            color: _deepBlue,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _WeatherHero(
                    locationName: _locationName,
                    weather: weather,
                    loadingLocation: _loadingLocation,
                    onGps: () => _useDeviceLocation(),
                    onRefresh: _loadWeather,
                    controller: _cityController,
                    onSearch: _searchCity,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 0),
                    child: _HourlySection(future: _hourlyFuture),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
                    child: _DailySection(
                      future: _dailyFuture,
                      onMore: _openForecast,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WeatherHero extends StatelessWidget {
  final String locationName;
  final Weather weather;
  final bool loadingLocation;
  final VoidCallback onGps;
  final VoidCallback onRefresh;
  final TextEditingController controller;
  final VoidCallback onSearch;

  const _WeatherHero({
    required this.locationName,
    required this.weather,
    required this.loadingLocation,
    required this.onGps,
    required this.onRefresh,
    required this.controller,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(22, MediaQuery.of(context).padding.top + 14, 22, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF65B5E9), Color(0xFF8BCBF0), Color(0xFFB8E0F7)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Weather Forecast', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              const Spacer(),
              _CircleAction(icon: Icons.my_location_rounded, onTap: onGps, tooltip: 'Lokasi GPS'),
              const SizedBox(width: 9),
              _CircleAction(icon: Icons.refresh_rounded, onTap: onRefresh, tooltip: 'Refresh'),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Icon(Icons.location_on_rounded, color: Colors.white, size: 19),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  locationName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white),
            ],
          ),
          if (loadingLocation)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: LinearProgressIndicator(
                minHeight: 3,
                backgroundColor: Colors.white30,
                color: Colors.white,
              ),
            ),
          const SizedBox(height: 17),
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.22),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(.35)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 14),
                const Icon(Icons.search_rounded, color: Colors.white),
                const SizedBox(width: 9),
                Expanded(
                  child: TextField(
                    controller: controller,
                    onSubmitted: (_) => onSearch(),
                    textInputAction: TextInputAction.search,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                    decoration: const InputDecoration(
                      hintText: 'Cari kota atau negara',
                      hintStyle: TextStyle(color: Colors.white70),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onSearch,
                  icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${weather.temperature.round()}°',
                      style: const TextStyle(color: Colors.white, fontSize: 76, height: 1, fontWeight: FontWeight.w300, letterSpacing: -3)),
                    const SizedBox(height: 5),
                    Text(weather.weatherDescription,
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                    if (weather.apparentTemperature != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text('Terasa ${weather.apparentTemperature!.round()}°',
                          style: const TextStyle(color: Colors.white70, fontSize: 13)),
                      ),
                    const SizedBox(height: 7),
                    Text('Pembaruan ${weather.time.replaceFirst('T', ' ')}',
                      style: const TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 5),
                child: Icon(_weatherIcon(weather.weatherCode), size: 112, color: const Color(0xFFFFF5C2)),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.92),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [BoxShadow(color: Color(0x1B2D6590), blurRadius: 16, offset: Offset(0, 7))],
            ),
            child: Row(
              children: [
                Expanded(child: _Metric(icon: Icons.water_drop_rounded, label: 'Humidity', value: '${weather.humidity}%')),
                _metricDivider(),
                Expanded(child: _Metric(icon: Icons.air_rounded, label: 'Wind', value: '${weather.windSpeed.toStringAsFixed(0)} km/h')),
                _metricDivider(),
                Expanded(child: _Metric(icon: Icons.thermostat_rounded, label: 'Feels like', value: '${(weather.apparentTemperature ?? weather.temperature).round()}°')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricDivider() => Container(width: 1, height: 38, color: const Color(0xFFE5EEF5));
}

class _CircleAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  const _CircleAction({required this.icon, required this.onTap, required this.tooltip});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withOpacity(.2),
    shape: const CircleBorder(),
    child: IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white, size: 20),
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
      padding: EdgeInsets.zero,
    ),
  );
}

class _Metric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Metric({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(icon, color: _deepBlue, size: 20),
      const SizedBox(height: 6),
      Text(value, style: const TextStyle(color: _navy, fontSize: 15, fontWeight: FontWeight.w800)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(color: _muted, fontSize: 10)),
    ],
  );
}

class _HourlySection extends StatelessWidget {
  final Future<List<HourlyForecast>> future;
  const _HourlySection({required this.future});

  @override
  Widget build(BuildContext context) {
    return _WhitePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(title: 'Hourly forecast', subtitle: 'Prakiraan cuaca per jam'),
          const SizedBox(height: 16),
          FutureBuilder<List<HourlyForecast>>(
            future: future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(height: 105, child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
              }
              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                return const Text('Prakiraan per jam belum tersedia.', style: TextStyle(color: _muted));
              }
              final items = snapshot.data!.take(8).toList();
              return SizedBox(
                height: 118,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 17),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final dt = DateTime.tryParse(item.time);
                    final hour = dt == null ? '--' : '${dt.hour.toString().padLeft(2, '0')}:00';
                    return SizedBox(
                      width: 53,
                      child: Column(
                        children: [
                          Text(index == 0 ? 'Now' : hour, style: TextStyle(color: index == 0 ? _deepBlue : _muted, fontSize: 11, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 12),
                          Icon(_weatherIcon(item.weatherCode), color: const Color(0xFFF2B94B), size: 27),
                          const SizedBox(height: 10),
                          Text('${item.temperature.round()}°', style: const TextStyle(color: _navy, fontSize: 16, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.water_drop, color: _sky, size: 10),
                              Text('${item.rainProbability}%', style: const TextStyle(color: _muted, fontSize: 9)),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DailySection extends StatelessWidget {
  final Future<List<DailyForecast>> future;
  final VoidCallback onMore;
  const _DailySection({required this.future, required this.onMore});

  @override
  Widget build(BuildContext context) {
    return _WhitePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: _SectionTitle(title: '7-day forecast', subtitle: 'Perkiraan cuaca mingguan')),
              TextButton(onPressed: onMore, child: const Text('More  ›', style: TextStyle(color: _deepBlue, fontWeight: FontWeight.w700))),
            ],
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<DailyForecast>>(
            future: future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
              }
              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                return const Text('Prakiraan harian belum tersedia.', style: TextStyle(color: _muted));
              }
              final items = snapshot.data!;
              return Column(
                children: items.map((item) {
                  final date = DateTime.tryParse(item.date);
                  final label = date == null ? item.date : _weekday(date.weekday);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        SizedBox(width: 42, child: Text(label, style: const TextStyle(color: _navy, fontWeight: FontWeight.w700, fontSize: 12))),
                        const SizedBox(width: 8),
                        Icon(_weatherIcon(item.weatherCode), color: const Color(0xFFF2B94B), size: 23),
                        const SizedBox(width: 8),
                        Expanded(child: Text('${item.rainProbability}% rain', style: const TextStyle(color: _muted, fontSize: 11))),
                        Text('${item.minTemperature.round()}°', style: const TextStyle(color: _muted, fontSize: 12)),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 75,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: ((item.maxTemperature - 10) / 35).clamp(.08, 1).toDouble(),
                              minHeight: 5,
                              backgroundColor: const Color(0xFFEAF2F8),
                              color: const Color(0xFFF3C36A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text('${item.maxTemperature.round()}°', style: const TextStyle(color: _navy, fontSize: 12, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.center,
            child: OutlinedButton(
              onPressed: onMore,
              style: OutlinedButton.styleFrom(
                foregroundColor: _deepBlue,
                side: const BorderSide(color: Color(0xFFD6EAF8)),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 28),
              ),
              child: const Text('View details'),
            ),
          ),
        ],
      ),
    );
  }
}

class ForecastPage extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String locationName;
  final WeatherService service;

  const ForecastPage({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.locationName,
    required this.service,
  });

  @override
  State<ForecastPage> createState() => _ForecastPageState();
}

class _ForecastPageState extends State<ForecastPage> {
  late Future<List<HourlyForecast>> _hourly;
  late Future<List<DailyForecast>> _daily;

  @override
  void initState() {
    super.initState();
    _hourly = widget.service.fetchHourly(widget.latitude, widget.longitude);
    _daily = widget.service.fetchDaily(widget.latitude, widget.longitude);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pale,
      appBar: AppBar(
        title: const Text('Weather details', style: TextStyle(color: _navy, fontWeight: FontWeight.w800, fontSize: 18)),
        backgroundColor: _pale,
        foregroundColor: _navy,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Text(widget.locationName, style: const TextStyle(color: _muted, fontWeight: FontWeight.w600)),
          const SizedBox(height: 18),
          _WhitePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(title: 'Next 24 hours', subtitle: 'Prakiraan suhu dan peluang hujan'),
                const SizedBox(height: 16),
                FutureBuilder<List<HourlyForecast>>(
                  future: _hourly,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                    if (snapshot.hasError || !snapshot.hasData) return const Text('Data prakiraan tidak tersedia.');
                    return Column(
                      children: snapshot.data!.map((item) {
                        final dt = DateTime.tryParse(item.time);
                        final hour = dt == null ? '--:--' : '${dt.hour.toString().padLeft(2, '0')}:00';
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          child: Row(
                            children: [
                              SizedBox(width: 55, child: Text(hour, style: const TextStyle(color: _muted, fontSize: 12))),
                              Icon(_weatherIcon(item.weatherCode), color: const Color(0xFFF2B94B)),
                              const SizedBox(width: 12),
                              Expanded(child: Text(Weather.describeWeatherCode(item.weatherCode), style: const TextStyle(color: _navy, fontSize: 12))),
                              Text('${item.rainProbability}% rain', style: const TextStyle(color: _muted, fontSize: 11)),
                              const SizedBox(width: 14),
                              Text('${item.temperature.round()}°', style: const TextStyle(color: _navy, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _WhitePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle(title: 'Next 7 days', subtitle: 'Suhu minimum, maksimum, dan hujan'),
                const SizedBox(height: 14),
                FutureBuilder<List<DailyForecast>>(
                  future: _daily,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                    if (snapshot.hasError || !snapshot.hasData) return const Text('Data prakiraan tidak tersedia.');
                    return Column(
                      children: snapshot.data!.map((item) {
                        final date = DateTime.tryParse(item.date);
                        final label = date == null ? item.date : '${_weekday(date.weekday)}, ${date.day}/${date.month}';
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(_weatherIcon(item.weatherCode), color: const Color(0xFFF2B94B)),
                          title: Text(label, style: const TextStyle(color: _navy, fontWeight: FontWeight.w700, fontSize: 13)),
                          subtitle: Text('Peluang hujan ${item.rainProbability}%', style: const TextStyle(color: _muted, fontSize: 11)),
                          trailing: Text('${item.minTemperature.round()}° / ${item.maxTemperature.round()}°', style: const TextStyle(color: _navy, fontWeight: FontWeight.w700)),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 10),
                FutureBuilder<List<DailyForecast>>(
                  future: _daily,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox.shrink();
                    final today = snapshot.data!.first;
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: const Color(0xFFEAF6FE), borderRadius: BorderRadius.circular(16)),
                      child: Row(
                        children: [
                          const Icon(Icons.wb_twilight_rounded, color: _deepBlue),
                          const SizedBox(width: 10),
                          Expanded(child: Text('Sunrise ${_clock(today.sunrise)}  •  Sunset ${_clock(today.sunset)}', style: const TextStyle(color: _navy, fontSize: 12, fontWeight: FontWeight.w600))),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text('Sumber data: Open-Meteo API', textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
    );
  }
}

class _WhitePanel extends StatelessWidget {
  final Widget child;
  const _WhitePanel({required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(23),
      boxShadow: const [BoxShadow(color: Color(0x102D6590), blurRadius: 18, offset: Offset(0, 7))],
    ),
    child: child,
  );
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(color: _navy, fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(color: _muted, fontSize: 11)),
    ],
  );
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: _sky,
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_rounded, color: Colors.white, size: 70),
          SizedBox(height: 15),
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 15),
          Text('Memuat cuaca...', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    ),
  );
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _pale,
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 65, color: _sky),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: _navy)),
            const SizedBox(height: 18),
            FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    ),
  );
}

String _weekday(int weekday) {
  const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return names[weekday - 1];
}

String _clock(String value) {
  if (value.length >= 16) return value.substring(11, 16);
  return value;
}

IconData _weatherIcon(int code) {
  if (code == 0) return Icons.wb_sunny_rounded;
  if (code == 1 || code == 2) return Icons.wb_cloudy_rounded;
  if (code == 3 || code == 45 || code == 48) return Icons.cloud_rounded;
  if (code >= 51 && code <= 67) return Icons.grain;
  if (code >= 71 && code <= 86) return Icons.ac_unit_rounded;
  if (code >= 95) return Icons.thunderstorm_rounded;
  return Icons.cloud_queue_rounded;
}
