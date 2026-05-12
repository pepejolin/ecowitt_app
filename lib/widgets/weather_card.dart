import 'package:flutter/material.dart';
import '../models/weather_data.dart';

class WeatherCard extends StatelessWidget {
  final SensorReading reading;
  final Color color;
  final IconData icon;

  const WeatherCard({
    super.key,
    required this.reading,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Container(
      decoration: BoxDecoration(
        color: brightness == Brightness.dark
            ? color.withValues(alpha: 0.15)
            : color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  reading.name,
                  style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            reading.value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: brightness == Brightness.dark ? Colors.white : Colors.black87,
              height: 1.1,
            ),
          ),
          if (reading.unit.isNotEmpty && reading.group != 'battery') ...[
            const SizedBox(height: 2),
            Text(
              reading.unit,
              style: TextStyle(
                fontSize: 13,
                color: brightness == Brightness.dark
                    ? Colors.grey[400]
                    : Colors.grey[600],
              ),
            ),
          ],
          if (reading.group == 'battery') ...[
            const SizedBox(height: 2),
            Text(
              reading.formattedValue,
              style: TextStyle(
                fontSize: 13,
                color: reading.value == 'Normal'
                    ? Colors.green
                    : Colors.orange,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
