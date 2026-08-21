import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:vybecabs_rider/main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GoogleMapController? _mapController;
  static const LatLng _fallback = LatLng(12.9716, 77.5946); // Bangalore
  bool _locating = true;
  bool _permissionDeniedForever = false;
  StreamSubscription<Position>? _positionSub;
  bool _hasCenteredOnce = false;

  @override
  void initState() {
    super.initState();
    _startLiveLocation();
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    super.dispose();
  }

  Future<void> _startLiveLocation() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          _locating = false;
          _permissionDeniedForever = true;
        });
        context.read<RideBloc>().add(const RideCurrentLocationSet(_fallback));
        return;
      }

      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        if (!mounted) return;
        setState(() => _locating = false);
        context.read<RideBloc>().add(const RideCurrentLocationSet(_fallback));
        return;
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() => _locating = false);
        context.read<RideBloc>().add(const RideCurrentLocationSet(_fallback));
        return;
      }

      _positionSub =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 5,
            ),
          ).listen(
            (pos) {
              if (!mounted) return;
              final position = LatLng(pos.latitude, pos.longitude);

              debugPrint(
                'LIVE GPS FIX: ${position.latitude}, ${position.longitude}',
              );
              context.read<RideBloc>().add(RideCurrentLocationSet(position));
              if (_locating) setState(() => _locating = false);
              final hasRoute =
                  context.read<RideBloc>().state.routePolyline.length >= 2;
              if (!hasRoute) {
                _moveCamera(position, firstFix: !_hasCenteredOnce);
              }
              _hasCenteredOnce = true;
            },
            onError: (_) {
              if (!mounted) return;
              setState(() => _locating = false);
              context.read<RideBloc>().add(
                const RideCurrentLocationSet(_fallback),
              );
            },
          );
    } catch (_) {
      if (!mounted) return;
      setState(() => _locating = false);
      context.read<RideBloc>().add(const RideCurrentLocationSet(_fallback));
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    final ride = context.read<RideBloc>().state;
    if (ride.routePolyline.length >= 2) {
      _fitRoute(ride.routePolyline);
    } else if (ride.currentLocation != null) {
      _moveCamera(ride.currentLocation!, firstFix: true);
    }
  }

  void _moveCamera(LatLng position, {bool firstFix = false}) {
    _mapController?.animateCamera(
      firstFix
          ? CameraUpdate.newLatLngZoom(position, 16)
          : CameraUpdate.newLatLng(position),
    );
  }

  void _fitRoute(List<LatLng> points) {
    if (points.length < 2) return;
    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(MapRouteUtils.boundsFor(points), 80),
    );
  }

  void _openWhereToSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.75,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Where to?',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: HardcodedData.dropLocations.length,
                      itemBuilder: (context, index) {
                        final loc = HardcodedData.dropLocations[index];

                        final drop = DropLocation.fromMap(loc);

                        return ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFF2F2F2),
                            child: Icon(
                              Icons.place_outlined,
                              color: Colors.black87,
                            ),
                          ),
                          title: Text(drop.name),
                          onTap: () {
                            context.read<RideBloc>().add(
                              RideDropSelected(drop),
                            );

                            Navigator.pop(sheetContext);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'VybeCabs',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Ride history',
            onPressed: () => context.push('/history'),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Log out',
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocConsumer<RideBloc, RideState>(
        listenWhen: (prev, curr) =>
            prev.status != curr.status ||
            prev.routePolyline.length != curr.routePolyline.length,
        listener: (context, state) {
          if (state.status == RideStatus.findingDriver) {
            context.push('/finding-driver');
          }
          if (state.routePolyline.length >= 2) {
            _fitRoute(state.routePolyline);
          }
        },
        builder: (context, state) {
          return Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: state.currentLocation ?? _fallback,
                  zoom: 15,
                ),
                onMapCreated: _onMapCreated,
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                zoomControlsEnabled: false,
                polylines: {
                  if (state.routePolyline.length >= 2)
                    Polyline(
                      polylineId: const PolylineId('preview-route'),
                      points: state.routePolyline,
                      color: Colors.black,
                      width: 6,
                      startCap: Cap.roundCap,
                      endCap: Cap.roundCap,
                      jointType: JointType.round,
                    ),
                },
                markers: {
                  if (state.drop != null)
                    Marker(
                      markerId: const MarkerId('drop'),
                      position: state.drop!.latLng,
                      infoWindow: InfoWindow(title: state.drop!.name),
                    ),
                },
              ),
              if (_locating)
                const Positioned(
                  top: 16,
                  left: 0,
                  right: 0,
                  child: Center(child: _LocatingBanner()),
                ),
              if (_permissionDeniedForever)
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: _PermissionDeniedBanner(
                    onOpenSettings: _openAppSettings,
                  ),
                ),
              Align(
                alignment: Alignment.bottomCenter,
                child: _BottomSheet(
                  state: state,
                  onWhereToTap: _openWhereToSheet,
                  onBookRide: () =>
                      context.read<RideBloc>().add(const RideBookRequested()),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LocatingBanner extends StatelessWidget {
  const _LocatingBanner();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(20),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 8),
            Text('Locating you…', style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _PermissionDeniedBanner extends StatelessWidget {
  final VoidCallback onOpenSettings;
  const _PermissionDeniedBanner({required this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.location_off_rounded, size: 18),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Location permission is off. Enable it in Settings to show your real position.',
                style: TextStyle(fontSize: 12),
              ),
            ),
            TextButton(
              onPressed: onOpenSettings,
              child: const Text('Settings'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomSheet extends StatelessWidget {
  final RideState state;
  final VoidCallback onWhereToTap;
  final VoidCallback onBookRide;

  const _BottomSheet({
    required this.state,
    required this.onWhereToTap,
    required this.onBookRide,
  });

  @override
  Widget build(BuildContext context) {
    final hasDrop = state.drop != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Where to?',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: onWhereToTap,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F6F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.black),
                  const SizedBox(width: 12),
                  Text(
                    hasDrop ? state.drop!.name : 'Search destination',
                    style: TextStyle(
                      fontSize: 15,
                      color: hasDrop ? Colors.black : Colors.black54,
                      fontWeight: hasDrop ? FontWeight.w700 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (hasDrop) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _InfoChip(
                  icon: Icons.currency_rupee_rounded,
                  label: state.fare.toStringAsFixed(0),
                ),
                _InfoChip(
                  icon: Icons.schedule_rounded,
                  label: '${state.etaMinutes} min ETA',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      context.read<RideBloc>().add(const RideReset());
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black87,
                      side: const BorderSide(color: Colors.black26, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onBookRide,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      'Book Ride',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
