import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:vybecabs_rider/main.dart';

class LiveTrackingScreen extends StatefulWidget {
  const LiveTrackingScreen({super.key});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  GoogleMapController? _mapController;
  int _fittedRouteKey = 0;
  bool _followCar = false;
  BitmapDescriptor? _carIcon;

  @override
  void initState() {
    super.initState();
    _loadCarIcon();
  }

  Future<void> _loadCarIcon() async {
    final icon = await MapMarkerIcons.loadCar();
    if (!mounted) return;
    setState(() => _carIcon = icon);
  }

  int _routeKey(List<LatLng> route) {
    if (route.length < 2) return 0;
    return Object.hash(
      route.length,
      route.first.latitude,
      route.first.longitude,
      route.last.latitude,
      route.last.longitude,
    );
  }

  Future<void> _fitRouteThenFollow(RideState state) async {
    final route = state.legRoute.isNotEmpty
        ? state.legRoute
        : state.routePolyline;
    final controller = _mapController;
    if (controller == null || route.length < 2) return;
    _followCar = false;
    _fittedRouteKey = _routeKey(route);
    try {
      await controller.animateCamera(
        CameraUpdate.newLatLngBounds(MapRouteUtils.boundsFor(route), 80),
      );
    } catch (_) {}
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    _followCar = true;
  }

  void _follow(LatLng car) {
    if (!_followCar) return;
    _mapController?.moveCamera(CameraUpdate.newLatLng(car));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<RideBloc, RideState>(
        listenWhen: (prev, curr) =>
            prev.status != curr.status ||
            prev.carPosition != curr.carPosition ||
            prev.routePolyline.length != curr.routePolyline.length ||
            prev.legRoute.length != curr.legRoute.length,
        listener: (context, state) {
          if (state.status == RideStatus.tripCompleted) {
            context.go('/trip-completed');
            return;
          }
          final fitRoute = state.legRoute.isNotEmpty
              ? state.legRoute
              : state.routePolyline;
          if (fitRoute.length >= 2 &&
              (state.status == RideStatus.enRouteToPickup ||
                  state.status == RideStatus.tripInProgress) &&
              _routeKey(fitRoute) != _fittedRouteKey) {
            _fitRouteThenFollow(state);
          }
          final car = state.carPosition;
          if (car != null) _follow(car);
        },
        builder: (context, state) {
          final pickup = state.currentLocation;
          final car = state.carPosition;
          if (pickup == null || state.driver == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(target: pickup, zoom: 15),
                onMapCreated: (c) {
                  _mapController = c;
                  final fitRoute = state.legRoute.isNotEmpty
                      ? state.legRoute
                      : state.routePolyline;
                  if (fitRoute.length >= 2) {
                    _fitRouteThenFollow(state);
                  }
                },
                zoomControlsEnabled: false,
                myLocationEnabled: false,
                compassEnabled: false,
                polylines: {
                  if (state.routePolyline.length >= 2)
                    Polyline(
                      polylineId: const PolylineId('route'),
                      points: state.routePolyline,
                      color: Colors.black,
                      width: 6,
                      startCap: Cap.roundCap,
                      endCap: Cap.roundCap,
                      jointType: JointType.round,
                    ),
                },
                markers: {
                  Marker(
                    markerId: const MarkerId('pickup'),
                    position: pickup,
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueAzure,
                    ),
                    infoWindow: const InfoWindow(title: 'Pickup'),
                  ),
                  if (state.drop != null)
                    Marker(
                      markerId: const MarkerId('drop'),
                      position: state.drop!.latLng,
                      infoWindow: InfoWindow(title: state.drop!.name),
                    ),
                  if (car != null)
                    Marker(
                      markerId: const MarkerId('car'),
                      position: car,
                      rotation: state.carRotation,
                      flat: true,
                      anchor: const Offset(0.5, 0.5),
                      zIndexInt: 3,
                      icon:
                          _carIcon ??
                          BitmapDescriptor.defaultMarkerWithHue(
                            BitmapDescriptor.hueYellow,
                          ),
                      infoWindow: const InfoWindow(title: 'Your driver'),
                    ),
                },
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    elevation: 3,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () {
                  
                    context.read<RideBloc>().add(const RideReset());
                    context.go('/home-screen');
                  
                      },
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: DriverInfoCard(
                  driver: state.driver!,
                  status: state.status,
                  etaMinutes: state.etaMinutes,
                  remainingSeconds: state.remainingSeconds,
                  onStartTrip: () => context.read<RideBloc>().add(
                    const RideTripStartRequested(),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
