import 'dart:math' as math;
import 'package:flutter/material.dart';

class WindCompass extends StatelessWidget {
  final double speed;
  final String speedUnit;
  final double gust;
  final String direction;

  static const _directions = [
    'N', 'NNE', 'NE', 'ENE',
    'E', 'ESE', 'SE', 'SSE',
    'S', 'SSW', 'SW', 'WSW',
    'W', 'WNW', 'NW', 'NNW',
  ];

  const WindCompass({
    super.key,
    required this.speed,
    this.speedUnit = '',
    this.gust = 0,
    this.direction = 'N',
  });

  double _directionToAngle(String dir) {
    final idx = _directions.indexOf(dir.toUpperCase());
    if (idx < 0) return 0;
    return idx * 22.5;
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final bgColor = brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.grey.withValues(alpha: 0.08);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text(
            'Viento',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 160,
            height: 160,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(160, 160),
                  painter: _CompassPainter(
                    angle: _directionToAngle(direction),
                    primaryColor: primaryColor,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      speed.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (speedUnit.isNotEmpty)
                      Text(
                        speedUnit,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            direction,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: primaryColor,
            ),
          ),
          if (gust > 0)
            Text(
              'Rácha: ${gust.toStringAsFixed(1)} $speedUnit',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[500],
              ),
            ),
        ],
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  final double angle;
  final Color primaryColor;

  _CompassPainter({required this.angle, required this.primaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final bgPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    final ringPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius, ringPaint);

    for (int i = 0; i < 8; i++) {
      final a = (i * 45) * math.pi / 180;
      final outer = Offset(
        center.dx + radius * 0.85 * math.cos(a),
        center.dy + radius * 0.85 * math.sin(a),
      );
      final inner = Offset(
        center.dx + radius * 0.7 * math.cos(a),
        center.dy + radius * 0.7 * math.sin(a),
      );
      canvas.drawLine(
        inner,
        outer,
        Paint()
          ..color = Colors.grey.withValues(alpha: 0.4)
          ..strokeWidth = 1.5,
      );
    }

    final radians = angle * math.pi / 180;
    final arrowPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;

    final tip = Offset(
      center.dx + radius * 0.65 * math.sin(radians),
      center.dy - radius * 0.65 * math.cos(radians),
    );
    final left = Offset(
      center.dx - radius * 0.2 * math.cos(radians) -
          radius * 0.12 * math.sin(radians),
      center.dy - radius * 0.2 * math.sin(radians) +
          radius * 0.12 * math.cos(radians),
    );
    final right = Offset(
      center.dx - radius * 0.2 * math.cos(radians) +
          radius * 0.12 * math.sin(radians),
      center.dy - radius * 0.2 * math.sin(radians) -
          radius * 0.12 * math.cos(radians),
    );

    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(right.dx, right.dy)
      ..close();

    canvas.drawPath(path, arrowPaint);

    canvas.drawCircle(center, 4, Paint()..color = Colors.grey[400]!);
  }

  @override
  bool shouldRepaint(_CompassPainter old) => old.angle != angle;
}
