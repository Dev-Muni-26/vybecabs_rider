import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vybecabs_rider/main.dart';

class RideHistoryScreen extends StatelessWidget {
  const RideHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rides = HardcodedData.rideHistory
        .map(RideHistoryItem.fromMap)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Ride History')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: rides.length,
        separatorBuilder: (_, i) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _RideTile(ride: rides[index]),
      ),
    );
  }
}

class _RideTile extends StatelessWidget {
  final RideHistoryItem ride;
  const _RideTile({required this.ride});

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('d MMM yyyy').format(DateTime.parse(ride.date));
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEFF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                date,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
              Text(
                '\u20B9${ride.fare.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _RouteRow(
            icon: Icons.trip_origin,
            label: ride.pickup,
            color: Colors.blue,
          ),
          const Padding(
            padding: EdgeInsets.only(left: 5),
            child: SizedBox(
              height: 16,
              child: VerticalDivider(thickness: 1.5, width: 1),
            ),
          ),
          _RouteRow(
            icon: Icons.place_rounded,
            label: ride.drop,
            color: Colors.red,
          ),
        ],
      ),
    );
  }
}

class _RouteRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _RouteRow({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}
