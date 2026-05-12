class WeatherData {
  final Map<String, dynamic> _json;

  WeatherData(this._json);

  List<SensorReading> get allReadings {
    final list = <SensorReading>[];

    void add(String group, String key, String label, {String? rawValue}) {
      final section = _json[group] as Map<String, dynamic>?;
      if (section == null) return;
      final item = section[key] as Map<String, dynamic>?;
      if (item == null) return;
      final val = rawValue ?? (item['value'] as String? ?? '');
      final unit = item['unit'] as String? ?? '';
      if (val.isNotEmpty) {
        list.add(SensorReading(label, val, unit, group, key));
      }
    }

    add('indoor', 'temperature', 'Temp. interior');
    add('indoor', 'humidity', 'Humedad interior');
    add('outdoor', 'temperature', 'Temp. exterior');
    add('outdoor', 'humidity', 'Humedad exterior');
    add('outdoor', 'feels_like', 'Sensación térmica');
    add('outdoor', 'dew_point', 'Punto de rocío');
    add('outdoor', 'wind_chill', 'Sensación viento');

    add('wind', 'wind_direction', 'Dirección viento');
    add('wind', 'wind_speed', 'Velocidad viento');
    add('wind', 'wind_gust', 'Racha viento');
    add('wind', 'max_daily_gust', 'Racha máx. diaria');

    add('rain', 'rain_rate', 'Tasa lluvia');
    add('rain', 'rain_daily', 'Lluvia hoy');
    add('rain', 'rain_weekly', 'Lluvia semana');
    add('rain', 'rain_monthly', 'Lluvia mes');
    add('rain', 'rain_yearly', 'Lluvia año');
    add('rain', 'rain_event', 'Lluvia evento');

    add('pressure', 'relative', 'Presión relativa');
    add('pressure', 'absolute', 'Presión absoluta');

    add('solar', 'solar_radiation', 'Radiación solar');
    add('solar', 'uv_index', 'Índice UV');

    add('battery', 'outdoor', 'Batería ext.', rawValue: null);

    return list;
  }
}

class SensorReading {
  final String name;
  final String value;
  final String unit;
  final String group;
  final String key;

  SensorReading(this.name, this.value, this.unit, this.group, this.key);

  String get formattedValue {
    if (unit.isEmpty && group == 'battery') {
      final v = int.tryParse(value);
      if (v != null) {
        return v >= 5 ? 'Normal' : 'Baja ($value)';
      }
      return value;
    }
    if (value.contains(unit)) return value;
    return '$value $unit';
  }
}
