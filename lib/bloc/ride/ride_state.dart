import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:vybecabs_rider/main.dart';

class RideState extends Equatable {
  final RideStatus status;
  final LatLng? currentLocation;
  final DropLocation? drop;
  final double fare;
  final int etaMinutes;
  final Driver? driver;
  final LatLng? carPosition;
  final double carRotation;
  final List<LatLng> routePolyline;
  final List<LatLng> tripRoute;
  final List<LatLng> legRoute;
  final int remainingSeconds;

  const RideState({
    this.status = RideStatus.idle,
    this.currentLocation,
    this.drop,
    this.fare = 0,
    this.etaMinutes = 0,
    this.driver,
    this.carPosition,
    this.carRotation = 0,
    this.routePolyline = const [],
    this.tripRoute = const [],
    this.legRoute = const [],
    this.remainingSeconds = 0,
  });

  RideState copyWith({
    RideStatus? status,
    LatLng? currentLocation,
    DropLocation? drop,
    double? fare,
    int? etaMinutes,
    Driver? driver,
    LatLng? carPosition,
    double? carRotation,
    List<LatLng>? routePolyline,
    List<LatLng>? tripRoute,
    List<LatLng>? legRoute,
    int? remainingSeconds,
  }) {
    return RideState(
      status: status ?? this.status,
      currentLocation: currentLocation ?? this.currentLocation,
      drop: drop ?? this.drop,
      fare: fare ?? this.fare,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      driver: driver ?? this.driver,
      carPosition: carPosition ?? this.carPosition,
      carRotation: carRotation ?? this.carRotation,
      routePolyline: routePolyline ?? this.routePolyline,
      tripRoute: tripRoute ?? this.tripRoute,
      legRoute: legRoute ?? this.legRoute,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
    );
  }

  @override
  List<Object?> get props => [
        status,
        currentLocation,
        drop,
        fare,
        etaMinutes,
        driver,
        carPosition,
        carRotation,
        routePolyline,
        tripRoute,
        legRoute,
        remainingSeconds,
      ];
}
