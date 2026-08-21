import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapRouteUtils {
  MapRouteUtils._();

  static List<LatLng> decodeEncodedPolyline(String encoded) {
    final points = <LatLng>[];
    var index = 0;
    var lat = 0;
    var lng = 0;

    while (index < encoded.length) {
      var shift = 0;
      var result = 0;
      int b;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final dLat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dLat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final dLng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dLng;

      points.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return points;
  }

  static List<LatLng> densifyStraight(LatLng start, LatLng end, {int steps = 40}) {
    final points = <LatLng>[];
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      points.add(LatLng(
        start.latitude + (end.latitude - start.latitude) * t,
        start.longitude + (end.longitude - start.longitude) * t,
      ));
    }
    return points;
  }

  static double distanceMeters(LatLng a, LatLng b) {
    const earthRadius = 6371000.0;
    final dLat = _toRad(b.latitude - a.latitude);
    final dLng = _toRad(b.longitude - a.longitude);
    final sinLat = math.sin(dLat / 2);
    final sinLng = math.sin(dLng / 2);
    final h = sinLat * sinLat +
        math.cos(_toRad(a.latitude)) *
            math.cos(_toRad(b.latitude)) *
            sinLng *
            sinLng;
    return 2 * earthRadius * math.asin(math.sqrt(h));
  }

  static List<double> cumulativeDistances(List<LatLng> path) {
    final distances = List<double>.filled(path.length, 0);
    for (var i = 1; i < path.length; i++) {
      distances[i] = distances[i - 1] + distanceMeters(path[i - 1], path[i]);
    }
    return distances;
  }

  static LatLng positionAlong(List<LatLng> path, double t) {
    return remainingAlong(path, t).first;
  }

  /// Remaining road line starting at the moving marker, through the rest of [path].
  static List<LatLng> remainingAlong(List<LatLng> path, double t) {
    if (path.isEmpty) return const [];
    if (path.length == 1 || t <= 0) return List<LatLng>.from(path);
    if (t >= 1) return [path.last];

    final distances = cumulativeDistances(path);
    final total = distances.last;
    if (total <= 0) return [path.last];

    final target = total * t;
    var endIndex = 1;
    while (endIndex < distances.length && distances[endIndex] < target) {
      endIndex++;
    }
    endIndex = endIndex.clamp(0, path.length - 1);
    final startIndex = math.max(0, endIndex - 1);
    final segmentStart = distances[startIndex];
    final segmentEnd = distances[endIndex];
    final span = segmentEnd - segmentStart;
    final localT = span <= 0 ? 1.0 : ((target - segmentStart) / span).clamp(0.0, 1.0);
    final a = path[startIndex];
    final b = path[endIndex];
    final current = LatLng(
      a.latitude + (b.latitude - a.latitude) * localT,
      a.longitude + (b.longitude - a.longitude) * localT,
    );
    return [current, ...path.sublist(endIndex)];
  }

  static double bearingDegrees(LatLng from, LatLng to) {
    final lat1 = _toRad(from.latitude);
    final lat2 = _toRad(to.latitude);
    final dLng = _toRad(to.longitude - from.longitude);
    final y = math.sin(dLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
    return (_toDeg(math.atan2(y, x)) + 360) % 360;
  }

  static LatLngBounds boundsFor(List<LatLng> points) {
    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLng = points.first.longitude;
    var maxLng = points.first.longitude;
    for (final p in points) {
      minLat = math.min(minLat, p.latitude);
      maxLat = math.max(maxLat, p.latitude);
      minLng = math.min(minLng, p.longitude);
      maxLng = math.max(maxLng, p.longitude);
    }
    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  static double _toRad(double deg) => deg * math.pi / 180;
  static double _toDeg(double rad) => rad * 180 / math.pi;
}


