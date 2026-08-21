import 'dart:convert';
import 'dart:io';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:vybecabs_rider/core/utils/map_route_utils.dart';

/// Road-snapped driving route (Google Directions, OSRM fallback).
class DirectionsService {
  DirectionsService._();

  static const _googleKey = 'AIzaSyD5At2xOuhNEd1sSkI91Fspe05IbhQkYu4';

  static Future<List<LatLng>> getDrivingRoute(LatLng origin, LatLng destination) async {
    final google = await _googleRoute(origin, destination);
    if (google.length >= 2) return google;

    final osrm = await _osrmRoute(origin, destination);
    if (osrm.length >= 2) return osrm;

    return MapRouteUtils.densifyStraight(origin, destination, steps: 80);
  }

  static Future<List<LatLng>> _googleRoute(LatLng origin, LatLng destination) async {
    final uri = Uri.https('maps.googleapis.com', '/maps/api/directions/json', {
      'origin': '${origin.latitude},${origin.longitude}',
      'destination': '${destination.latitude},${destination.longitude}',
      'mode': 'driving',
      'key': _googleKey,
    });
    try {
      final body = await _get(uri);
      if (body == null) return const [];
      final json = jsonDecode(body) as Map<String, dynamic>;
      if (json['status'] != 'OK') return const [];
      final routes = json['routes'] as List<dynamic>?;
      if (routes == null || routes.isEmpty) return const [];
      final overview = (routes.first as Map<String, dynamic>)['overview_polyline'];
      final encoded = (overview as Map<String, dynamic>?)?['points'] as String?;
      if (encoded == null || encoded.isEmpty) return const [];
      return MapRouteUtils.decodeEncodedPolyline(encoded);
    } catch (_) {
      return const [];
    }
  }

  static Future<List<LatLng>> _osrmRoute(LatLng origin, LatLng destination) async {
    final uri = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '${origin.longitude},${origin.latitude};'
      '${destination.longitude},${destination.latitude}'
      '?overview=full&geometries=geojson',
    );
    try {
      final body = await _get(uri);
      if (body == null) return const [];
      final json = jsonDecode(body) as Map<String, dynamic>;
      if (json['code'] != 'Ok') return const [];
      final routes = json['routes'] as List<dynamic>?;
      if (routes == null || routes.isEmpty) return const [];
      final geometry = (routes.first as Map<String, dynamic>)['geometry']
          as Map<String, dynamic>?;
      final coords = geometry?['coordinates'] as List<dynamic>?;
      if (coords == null || coords.isEmpty) return const [];
      return coords.map((c) {
        final pair = c as List<dynamic>;
        return LatLng((pair[1] as num).toDouble(), (pair[0] as num).toDouble());
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<String?> _get(Uri uri) async {
    final client = HttpClient();
    try {
      client.connectionTimeout = const Duration(seconds: 8);
      final request = await client.getUrl(uri);
      final response = await request.close().timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      return await response.transform(utf8.decoder).join();
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
