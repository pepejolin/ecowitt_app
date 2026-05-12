import 'dart:convert';
import 'package:http/http.dart' as http;

class EcowittCloudService {
  final String appKey;
  final String apiKey;
  final String mac;

  EcowittCloudService({
    required this.appKey,
    required this.apiKey,
    required this.mac,
  });

  Future<Map<String, dynamic>> fetchData() async {
    final uri = Uri.https('api.ecowitt.net', '/api/v3/device/real_time', {
      'application_key': appKey,
      'api_key': apiKey,
      'mac': mac,
      'call_back': 'all',
      'temp_unitid': '1',
      'pressure_unitid': '3',
      'rainfall_unitid': '12',
      'wind_speed_unitid': '6',
    });

    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    if (json['code'] != 0) {
      throw Exception(json['msg'] ?? 'Error de API');
    }

    return json['data'] as Map<String, dynamic>;
  }
}
