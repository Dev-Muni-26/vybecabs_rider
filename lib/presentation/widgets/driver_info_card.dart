import 'package:flutter/material.dart';
import 'package:vybecabs_rider/main.dart';

class DriverInfoCard extends StatelessWidget {
  final Driver driver;
  final RideStatus status;
  final int etaMinutes;
  final int remainingSeconds;
  final VoidCallback? onStartTrip;

  const DriverInfoCard({
    super.key,
    required this.driver,
    required this.status,
    required this.etaMinutes,
    this.remainingSeconds = 0,
    this.onStartTrip,
  });

  String get _statusLabel {
    switch (status) {
      case RideStatus.enRouteToPickup:
        return 'Driver is on the way';
      case RideStatus.driverArrived:
        return 'Driver has arrived';
      case RideStatus.tripInProgress:
        return 'Trip in progress';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _statusLabel,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (status == RideStatus.enRouteToPickup ||
                  status == RideStatus.tripInProgress)
                Text(
                  remainingSeconds > 0 ? '${remainingSeconds}s' : '0s',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundImage: AssetImage(driver.photoUrl),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      driver.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${driver.carModel} • ${driver.carNumber}',
                      style: const TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 2),
                        Text(driver.rating.toStringAsFixed(1)),
                      ],
                    ),
                  ],
                ),
              ),
              Material(
                color: const Color(0xFFF2F2F2),
                shape: const CircleBorder(),
                child: IconButton(
                  icon: const Icon(Icons.call_rounded),
                  onPressed: () {}, // dummy — no real calling backend
                ),
              ),
            ],
          ),
          if (status == RideStatus.driverArrived && onStartTrip != null) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onStartTrip,
              child: const Text('Start Trip'),
            ),
          ],
        ],
      ),
    );
  }
}
