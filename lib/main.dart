import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/ecowitt_service.dart';
import 'models/weather_data.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const EcowittApp());
}

class EcowittApp extends StatelessWidget {
  const EcowittApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ecowitt',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const SetupScreen(),
    );
  }
}

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _appKeyCtrl = TextEditingController();
  final _apiKeyCtrl = TextEditingController();
  final _macCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    _appKeyCtrl.text = prefs.getString('appKey') ?? '';
    _apiKeyCtrl.text = prefs.getString('apiKey') ?? '';
    _macCtrl.text = prefs.getString('mac') ?? '';
    setState(() => _initialized = true);
  }

  @override
  void dispose() {
    _appKeyCtrl.dispose();
    _apiKeyCtrl.dispose();
    _macCtrl.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final appKey = _appKeyCtrl.text.trim();
    final apiKey = _apiKeyCtrl.text.trim();
    final mac = _macCtrl.text.trim();
    if (appKey.isEmpty || apiKey.isEmpty || mac.isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final service = EcowittCloudService(
        appKey: appKey,
        apiKey: apiKey,
        mac: mac,
      );
      final data = await service.fetchData();
      final readings = WeatherData(data).allReadings;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('appKey', appKey);
      await prefs.setString('apiKey', apiKey);
      await prefs.setString('mac', mac);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(initialReadings: readings),
        ),
      );
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.cloud_outlined, size: 80, color: Colors.teal),
            const SizedBox(height: 16),
            Text(
              'Conectar a Ecowitt.net',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              '1. Ve a ecowitt.net → Perfil → API Keys\n'
              '2. Crea Application Key y API Key\n'
              '3. Copia la MAC de tu estación',
              style: TextStyle(color: Colors.grey, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _appKeyCtrl,
              decoration: const InputDecoration(
                labelText: 'Application Key',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _apiKeyCtrl,
              decoration: const InputDecoration(
                labelText: 'API Key',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _macCtrl,
              decoration: const InputDecoration(
                labelText: 'MAC (ej: 94:3C:C6:XX:XX:XX)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ),
            FilledButton.icon(
              onPressed: _loading ? null : _connect,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(_loading ? 'Conectando...' : 'Conectar'),
            ),
          ],
        ),
      ),
    );
  }
}
