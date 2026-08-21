import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapMarkerIcons {
  MapMarkerIcons._();

  static BitmapDescriptor? car;

  static Future<BitmapDescriptor> loadCar() async {
    if (car != null) return car!;
    car = await _paintCar();
    return car!;
  }

  static Future<BitmapDescriptor> _paintCar() async {
    const size = 128.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final center = Offset(size / 2, size / 2);
    canvas.translate(center.dx, center.dy);

    const bodyW = size * 0.42;
    const bodyH = size * 0.78;

    // Soft shadow so the car reads on the black route.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(0, 3), width: bodyW, height: bodyH),
        const Radius.circular(18),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );

    // Wheels
    final wheelPaint = Paint()..color = const Color(0xFF1A1A1A);
    const wheelW = size * 0.09;
    const wheelH = size * 0.18;
    void wheel(double x, double y) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: wheelW, height: wheelH),
          const Radius.circular(4),
        ),
        wheelPaint,
      );
    }

    wheel(-bodyW * 0.58, -bodyH * 0.22);
    wheel(bodyW * 0.58, -bodyH * 0.22);
    wheel(-bodyW * 0.58, bodyH * 0.22);
    wheel(bodyW * 0.58, bodyH * 0.22);

    // Taxi body
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: bodyW, height: bodyH),
      const Radius.circular(16),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFFFFC107));
    canvas.drawRRect(
      body,
      Paint()
        ..color = const Color(0xFF111111)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Hood / roof stripe
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: bodyW * 0.18,
          height: bodyH * 0.72,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF111111),
    );

    final glass = Paint()..color = const Color(0xFF81D4FA);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, -bodyH * 0.22),
          width: bodyW * 0.62,
          height: bodyH * 0.18,
        ),
        const Radius.circular(6),
      ),
      glass,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, bodyH * 0.2),
          width: bodyW * 0.62,
          height: bodyH * 0.14,
        ),
        const Radius.circular(5),
      ),
      glass,
    );

    // Headlights (front = up)
    final light = Paint()..color = const Color(0xFFFFFDE7);
    canvas.drawCircle(Offset(-bodyW * 0.22, -bodyH * 0.42), 4.5, light);
    canvas.drawCircle(Offset(bodyW * 0.22, -bodyH * 0.42), 4.5, light);

    final picture = recorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();
    return BitmapDescriptor.bytes(
      bytes,
      width: 40,
      height: 40,
    );
  }
}
