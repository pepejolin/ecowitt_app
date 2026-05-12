import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_data.dart';
import '../services/ecowitt_service.dart';
import '../widgets/weather_card.dart';
import '../widgets/wind_compass.dart';
import '../widgets/pressure_chart.dart';

class HomeScreen extends StatefulWidget {
  final List<SensorReading> initialReadings;

  const HomeScreen({super.key, required this.initialReadings});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<SensorReading> _readings = [];
  Timer? _timer;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _readings = widget.initialReadings;
    _startPolling();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startPolling() {
    _timer = Timer.periodic(const Duration(seconds: 60), (_) => _refresh());
  }

  Future<void> _refresh() async {
    final prefs = await SharedPreferences.getInstance();
    final appKey = prefs.getString('appKey');
    final apiKey = prefs.getString('apiKey');
    final mac = prefs.getString('mac');
    if (appKey == null || apiKey == null || mac == null) return;

    setState(() => _loading = true);
    try {
      final service = EcowittCloudService(
        appKey: appKey,
        apiKey: apiKey,
        mac: mac,
      );
      final data = await service.fetchData();
      final readings = WeatherData(data).allReadings;
      if (mounted) setState(() => _readings = readings);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  SensorReading? _find(String group, String key) {
    try {
      return _readings.firstWhere(
        (r) => r.group == group && r.key == key,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final indoorTemp = _find('indoor', 'temperature');
    final indoorHum = _find('indoor', 'humidity');
    final outdoorTemp = _find('outdoor', 'temperature');
    final outdoorHum = _find('outdoor', 'humidity');
    final feelsLike = _find('outdoor', 'feels_like');
    final dewPoint = _find('outdoor', 'dew_point');

    final windSpeed = _find('wind', 'wind_speed');
    final windGust = _find('wind', 'wind_gust');
    final windDir = _find('wind', 'wind_direction');

    final rainRate = _find('rain', 'rain_rate');
    final rainDaily = _find('rain', 'rain_daily');
    final rainWeekly = _find('rain', 'rain_weekly');
    final rainMonthly = _find('rain', 'rain_monthly');
    final rainYearly = _find('rain', 'rain_yearly');

    final pressureRel = _find('pressure', 'relative');
    final pressureAbs = _find('pressure', 'absolute');

    final solarRad = _find('solar', 'solar_radiation');
    final uvIndex = _find('solar', 'uv_index');

    final battery = _find('battery', 'outdoor');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ecowitt'),
        centerTitle: true,
        actions: [
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _refresh,
            ),
        ],
      ),
      body: _readings.isEmpty
          ? const Center(child: Text('No hay datos disponibles'))
          : RefreshIndicator(
              onRefresh: _refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (indoorTemp != null || indoorHum != null)
                      _SectionHeader(
                        title: 'Interior',
                        icon: Icons.home,
                        color: Colors.teal,
                      ),
                    if (indoorTemp != null || indoorHum != null)
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          if (indoorTemp != null)
                            WeatherCard(
                              reading: indoorTemp,
                              color: Colors.teal,
                              icon: Icons.thermostat,
                            ),
                          if (indoorHum != null)
                            WeatherCard(
                              reading: indoorHum,
                              color: Colors.teal,
                              icon: Icons.water_drop,
                            ),
                        ],
                      ),
                    if (indoorTemp != null || indoorHum != null)
                      const SizedBox(height: 16),
                    if (outdoorTemp != null ||
                        outdoorHum != null ||
                        feelsLike != null ||
                        dewPoint != null)
                      _SectionHeader(
                        title: 'Exterior',
                        icon: Icons.outdoor_grill,
                        color: Colors.blue,
                      ),
                    if (outdoorTemp != null ||
                        outdoorHum != null ||
                        feelsLike != null ||
                        dewPoint != null)
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          if (outdoorTemp != null)
                            WeatherCard(
                              reading: outdoorTemp,
                              color: Colors.blue,
                              icon: Icons.thermostat,
                            ),
                          if (outdoorHum != null)
                            WeatherCard(
                              reading: outdoorHum,
                              color: Colors.blue,
                              icon: Icons.water_drop,
                            ),
                          if (feelsLike != null)
                            WeatherCard(
                              reading: feelsLike,
                              color: Colors.lightBlue,
                              icon: Icons.air,
                            ),
                          if (dewPoint != null)
                            WeatherCard(
                              reading: dewPoint,
                              color: Colors.indigo,
                              icon: Icons.grain,
                            ),
                        ],
                      ),
                    if (outdoorTemp != null ||
                        outdoorHum != null ||
                        feelsLike != null ||
                        dewPoint != null)
                      const SizedBox(height: 16),
                    if (windSpeed != null)
                      _SectionHeader(
                        title: 'Viento',
                        icon: Icons.air,
                        color: Colors.cyan,
                      ),
                    if (windSpeed != null) ...[
                      WindCompass(
                        speed: double.tryParse(windSpeed.value) ?? 0,
                        speedUnit: windSpeed.unit,
                        gust: double.tryParse(windGust?.value ?? '0') ?? 0,
                        direction: windDir?.value ?? 'N',
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (rainRate != null ||
                        rainDaily != null ||
                        rainWeekly != null ||
                        rainMonthly != null ||
                        rainYearly != null)
                      _SectionHeader(
                        title: 'Lluvia',
                        icon: Icons.water,
                        color: Colors.lightBlue,
                      ),
                    if (rainRate != null ||
                        rainDaily != null ||
                        rainWeekly != null ||
                        rainMonthly != null ||
                        rainYearly != null)
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          if (rainRate != null)
                            WeatherCard(
                              reading: rainRate,
                              color: Colors.lightBlue,
                              icon: Icons.speed,
                            ),
                          if (rainDaily != null)
                            WeatherCard(
                              reading: rainDaily,
                              color: Colors.blue,
                              icon: Icons.today,
                            ),
                          if (rainWeekly != null)
                            WeatherCard(
                              reading: rainWeekly,
                              color: Colors.indigo,
                              icon: Icons.calendar_view_week,
                            ),
                          if (rainMonthly != null)
                            WeatherCard(
                              reading: rainMonthly,
                              color: Colors.deepPurple,
                              icon: Icons.calendar_month,
                            ),
                          if (rainYearly != null)
                            WeatherCard(
                              reading: rainYearly,
                              color: Colors.purple,
                              icon: Icons.calendar_today,
                            ),
                        ],
                      ),
                    if (rainRate != null ||
                        rainDaily != null ||
                        rainWeekly != null ||
                        rainMonthly != null ||
                        rainYearly != null)
                      const SizedBox(height: 16),
                    if (pressureRel != null && pressureAbs != null)
                      _SectionHeader(
                        title: 'Presión',
                        icon: Icons.speed,
                        color: Colors.purple,
                      ),
                    if (pressureRel != null && pressureAbs != null) ...[
                      PressureChart(
                        relativePressure:
                            double.tryParse(pressureRel.value) ?? 0,
                        absolutePressure:
                            double.tryParse(pressureAbs.value) ?? 0,
                        unit: pressureRel.unit,
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (solarRad != null || uvIndex != null)
                      _SectionHeader(
                        title: 'Solar',
                        icon: Icons.sunny,
                        color: Colors.amber,
                      ),
                    if (solarRad != null || uvIndex != null)
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          if (solarRad != null)
                            WeatherCard(
                              reading: solarRad,
                              color: Colors.amber,
                              icon: Icons.light_mode,
                            ),
                          if (uvIndex != null)
                            WeatherCard(
                              reading: uvIndex,
                              color: Colors.deepOrange,
                              icon: Icons.wb_sunny,
                            ),
                        ],
                      ),
                    if (battery != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: battery.value == 'Normal'
                              ? Colors.green.withValues(alpha: 0.1)
                              : Colors.orange.withValues(alpha: 0.1),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              battery.value == 'Normal'
                                  ? Icons.battery_full
                                  : Icons.battery_alert,
                              color: battery.value == 'Normal'
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Batería exterior: ${battery.formattedValue}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
