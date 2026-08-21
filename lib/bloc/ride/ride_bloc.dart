import 'dart:async';
import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:vybecabs_rider/main.dart';

class RideBloc extends Bloc<RideEvent, RideState> {
  Timer? _simTimer;
  List<LatLng> _path = [];
  LatLng? _previousCar;
  double _lastRotation = 0;

  static const _pickupDuration = Duration(milliseconds: 5500);
  static const _tripDuration = Duration(seconds: 20);
  static const _tick = Duration(milliseconds: 50);

  RideBloc() : super(const RideState()) {
    on<RideCurrentLocationSet>(_onCurrentLocationSet);
    on<RideDropSelected>(_onDropSelected);
    on<RideBookRequested>(_onBookRequested);
    on<RideDriverAssigned>(_onDriverAssigned);
    on<RidePositionTicked>(_onPositionTicked);
    on<RideTripStartRequested>(_onTripStartRequested);
    on<RideReset>(_onReset);
  }

  void _onCurrentLocationSet(
    RideCurrentLocationSet event,
    Emitter<RideState> emit,
  ) {
    emit(state.copyWith(currentLocation: event.position));
  }

  Future<void> _onDropSelected(
    RideDropSelected event,
    Emitter<RideState> emit,
  ) async {
    final pickup = state.currentLocation;

    emit(
      state.copyWith(
        status: RideStatus.dropSelected,
        drop: event.location,
        fare: 0,
        etaMinutes: 0,
        routePolyline: const [],
        tripRoute: const [],
      ),
    );

    if (pickup == null) return;

    final route = await DirectionsService.getDrivingRoute(
      pickup,
      event.location.latLng,
    );

    if (isClosed) return;

    if (state.drop != event.location) return;

    final distanceKm = _calculateRouteDistanceKm(route);

    final fare = HardcodedData.calculateFare(distanceKm);

    final etaMinutes = HardcodedData.calculateEtaMinutes(distanceKm);

    emit(
      state.copyWith(
        routePolyline: route,
        tripRoute: route,
        fare: fare,
        etaMinutes: etaMinutes,
      ),
    );
  }

  Future<void> _onBookRequested(
    RideBookRequested event,
    Emitter<RideState> emit,
  ) async {
    emit(state.copyWith(status: RideStatus.findingDriver));
    await Future.delayed(const Duration(milliseconds: 3500));
    if (!isClosed) add(const RideDriverAssigned());
  }

  Future<void> _onDriverAssigned(
    RideDriverAssigned event,
    Emitter<RideState> emit,
  ) async {
    final pickup = state.currentLocation;
    if (pickup == null) return;
final random = Random();
    final driverData = HardcodedData
    .assignedDrivers[random.nextInt(HardcodedData.assignedDrivers.length)];
    final driver = Driver.fromMap(driverData);
    emit(state.copyWith(status: RideStatus.driverAssigned, driver: driver));

    final start = LatLng(pickup.latitude + 0.007, pickup.longitude - 0.006);
    final path = await DirectionsService.getDrivingRoute(start, pickup);
    if (isClosed) return;

    _startPathAnimation(
      path: path,
      duration: _pickupDuration,
      movingStatus: RideStatus.enRouteToPickup,
      emit: emit,
    );
  }

  Future<void> _onTripStartRequested(
    RideTripStartRequested event,
    Emitter<RideState> emit,
  ) async {
    final pickup = state.currentLocation;
    final drop = state.drop;
    if (pickup == null || drop == null) return;

    if (state.status != RideStatus.driverArrived) return;

    emit(state.copyWith(status: RideStatus.tripInProgress));

    var path = state.tripRoute;
    final needsTripRoute =
        path.length < 2 ||
        MapRouteUtils.distanceMeters(path.last, drop.latLng) > 80;
    if (needsTripRoute) {
      path = await DirectionsService.getDrivingRoute(pickup, drop.latLng);
    }
    if (isClosed) return;

    _startPathAnimation(
      path: path,
      duration: _tripDuration,
      movingStatus: RideStatus.tripInProgress,
      emit: emit,
    );
  }

  void _startPathAnimation({
    required List<LatLng> path,
    required Duration duration,
    required RideStatus movingStatus,
    required Emitter<RideState> emit,
  }) {
    _simTimer?.cancel();
    _path = path.length >= 2
        ? path
        : [
            state.currentLocation ??
                (path.isNotEmpty ? path.first : const LatLng(12.9716, 77.5946)),
            state.drop?.latLng ??
                (path.isNotEmpty ? path.last : const LatLng(12.9716, 77.5946)),
          ];
    _previousCar = _path.first;
    _lastRotation = MapRouteUtils.bearingDegrees(
      _path.first,
      _path[_path.length > 1 ? 1 : 0],
    );

    emit(
      state.copyWith(
        status: movingStatus,
        carPosition: _path.first,
        carRotation: _lastRotation,
        routePolyline: _path,
        legRoute: _path,
        tripRoute: movingStatus == RideStatus.tripInProgress
            ? _path
            : state.tripRoute,
        remainingSeconds: (duration.inMilliseconds / 1000).ceil(),
      ),
    );

    final startedAt = DateTime.now();
    _simTimer = Timer.periodic(_tick, (timer) {
      final elapsed = DateTime.now().difference(startedAt);
      final t = (elapsed.inMilliseconds / duration.inMilliseconds).clamp(
        0.0,
        1.0,
      );
      final position = MapRouteUtils.positionAlong(_path, t);
      final prev = _previousCar ?? position;
      if (MapRouteUtils.distanceMeters(prev, position) > 1) {
        _lastRotation = MapRouteUtils.bearingDegrees(prev, position);
      }
      _previousCar = position;
      final remaining = ((1 - t) * duration.inMilliseconds / 1000).ceil();

      if (t >= 1) {
        timer.cancel();
        if (!isClosed) {
          add(
            RidePositionTicked(
              _path.last,
              rotation: _lastRotation,
              remainingSeconds: 0,
              progress: 1,
              pathFinished: true,
            ),
          );
        }
        return;
      }
      if (!isClosed) {
        add(
          RidePositionTicked(
            position,
            rotation: _lastRotation,
            remainingSeconds: remaining,
            progress: t,
          ),
        );
      }
    });
  }

  void _onPositionTicked(RidePositionTicked event, Emitter<RideState> emit) {
    final finishedPickupLeg =
        event.pathFinished && (state.status == RideStatus.enRouteToPickup);
    final finishedDropLeg =
        event.pathFinished && (state.status == RideStatus.tripInProgress);

    emit(
      state.copyWith(
        carPosition: event.position,
        carRotation: event.rotation,
        remainingSeconds: event.remainingSeconds,
        routePolyline: MapRouteUtils.remainingAlong(_path, event.progress),
        status: finishedPickupLeg
            ? RideStatus.driverArrived
            : finishedDropLeg
            ? RideStatus.tripCompleted
            : state.status,
        etaMinutes: event.pathFinished ? 0 : state.etaMinutes,
      ),
    );
  }

  void _onReset(RideReset event, Emitter<RideState> emit) {
    _simTimer?.cancel();
    emit(RideState(currentLocation: state.currentLocation));
  }

  @override
  Future<void> close() {
    _simTimer?.cancel();
    return super.close();
  }

  double _calculateRouteDistanceKm(List<LatLng> route) {
    if (route.length < 2) return 0;

    double totalMeters = 0;

    for (int i = 0; i < route.length - 1; i++) {
      totalMeters += MapRouteUtils.distanceMeters(route[i], route[i + 1]);
    }

    return totalMeters / 1000;
  }
}
