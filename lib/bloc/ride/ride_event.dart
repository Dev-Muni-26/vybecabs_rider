import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:vybecabs_rider/main.dart';

sealed class RideEvent extends Equatable {
  const RideEvent();
  @override
  List<Object?> get props => [];
}

/// Home screen calls this once it has the device's current position.
class RideCurrentLocationSet extends RideEvent {
  final LatLng position;
  const RideCurrentLocationSet(this.position);
  @override
  List<Object?> get props => [position];
}

class RideDropSelected extends RideEvent {
  final DropLocation location;
  const RideDropSelected(this.location);
  @override
  List<Object?> get props => [location];
}

class RideBookRequested extends RideEvent {
  const RideBookRequested();
}

/// Internal: fired by the fake "search for driver" timer.
class RideDriverAssigned extends RideEvent {
  const RideDriverAssigned();
}

/// Internal: fired every timer tick while the car animates along a path.
class RidePositionTicked extends RideEvent {
  final LatLng position;
  final double rotation;
  final int remainingSeconds;
  final double progress;
  final bool pathFinished;
  const RidePositionTicked(
    this.position, {
    this.rotation = 0,
    this.remainingSeconds = 0,
    this.progress = 0,
    this.pathFinished = false,
  });
  @override
  List<Object?> get props =>
      [position, rotation, remainingSeconds, progress, pathFinished];
}

class RideTripStartRequested extends RideEvent {
  const RideTripStartRequested();
}

class RideReset extends RideEvent {
  const RideReset();
}
