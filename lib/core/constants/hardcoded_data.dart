import 'package:google_maps_flutter/google_maps_flutter.dart';


class HardcodedData {
  HardcodedData._();

  static const List<Map<String, dynamic>> dropLocations = [
    {'name': 'Koramangala 5th Block', 'lat': 12.9352, 'lng': 77.6245},
    {'name': 'Indiranagar Metro Station', 'lat': 12.9784, 'lng': 77.6408},
    {'name': 'MG Road', 'lat': 12.9756, 'lng': 77.6068},
    {'name': 'Whitefield ITPL', 'lat': 12.9863, 'lng': 77.7371},
    {'name': 'Electronic City Phase 1', 'lat': 12.8452, 'lng': 77.6602},
    {'name': 'Rajajinagar', 'lat': 12.9917, 'lng': 77.5550},
    {'name': 'Malleshwaram', 'lat': 13.0031, 'lng': 77.5706},
    {'name': 'Jayanagar 4th Block', 'lat': 12.9250, 'lng': 77.5938},
    {'name': 'BTM Layout', 'lat': 12.9166, 'lng': 77.6101},
    {'name': 'HSR Layout', 'lat': 12.9116, 'lng': 77.6389},
    {'name': 'Marathahalli', 'lat': 12.9591, 'lng': 77.6974},
    {'name': 'Hebbal', 'lat': 13.0358, 'lng': 77.5970},
    {'name': 'Yeshwanthpur', 'lat': 13.0280, 'lng': 77.5400},
    {'name': 'Banashankari', 'lat': 12.9255, 'lng': 77.5468},
    {'name': 'Bellandur', 'lat': 12.9352, 'lng': 77.6764},
    {'name': 'KR Puram', 'lat': 13.0070, 'lng': 77.6950},
    {'name': 'Majestic', 'lat': 12.9767, 'lng': 77.5713},
    {'name': 'JP Nagar', 'lat': 12.9063, 'lng': 77.5857},
    {'name': 'Vijayanagar', 'lat': 12.9719, 'lng': 77.5300},
    {'name': 'Cunningham Road', 'lat': 12.9883, 'lng': 77.5946},
  ];

 static const List<Map<String, dynamic>> assignedDrivers = [
  {
    'name': 'Elon Musk',
    'photoUrl':
        'https://upload.wikimedia.org/wikipedia/commons/0/0d/Elon_Musk.jpg',
    'carModel': 'Tesla Model Y',
    'carNumber': 'KA 26 AM 4316',
    'rating': 4.8,
  },
  {
    'name': 'Jeff Bezos',
    'photoUrl':
        'https://upload.wikimedia.org/wikipedia/commons/6/6d/Jeff_Bezos_2018.jpg',
    'carModel': 'Mercedes-Benz EQS',
    'carNumber': 'KA 01 JB 1001',
    'rating': 4.9,
  },
  {
    'name': 'Bill Gates',
    'photoUrl':
        'https://upload.wikimedia.org/wikipedia/commons/a/a0/Bill_Gates_2018.jpg',
    'carModel': 'Porsche Taycan',
    'carNumber': 'KA 03 BG 1955',
    'rating': 4.9,
  },
  {
    'name': 'Mark Zuckerberg',
    'photoUrl':
        'https://upload.wikimedia.org/wikipedia/commons/5/5f/Mark_Zuckerberg_F8_2019_Keynote.jpg',
    'carModel': 'BMW i7',
    'carNumber': 'KA 05 MZ 2004',
    'rating': 4.8,
  },
];
  static const List<Map<String, dynamic>> rideHistory = [
    {
      'date': '2026-08-18',
      'pickup': 'HSR Layout',
      'drop': 'Koramangala 5th Block',
      'fare': 143.0,
    },
    {
      'date': '2026-08-16',
      'pickup': 'Whitefield ITPL',
      'drop': 'MG Road',
      'fare': 320.0,
    },
    {
      'date': '2026-08-14',
      'pickup': 'Indiranagar Metro Station',
      'drop': 'Electronic City Phase 1',
      'fare': 410.0,
    },
    {
      'date': '2026-08-11',
      'pickup': 'BTM Layout',
      'drop': 'MG Road',
      'fare': 180.0,
    },
    {
      'date': '2026-08-09',
      'pickup': 'Koramangala 5th Block',
      'drop': 'Whitefield ITPL',
      'fare': 375.0,
    },
    {
      'date': '2026-08-06',
      'pickup': 'MG Road',
      'drop': 'HSR Layout',
      'fare': 160.0,
    },
  ];


  static List<LatLng> driverToPickupPath(LatLng pickup) {
    return [
      LatLng(pickup.latitude + 0.010, pickup.longitude - 0.012),
      LatLng(pickup.latitude + 0.008, pickup.longitude - 0.009),
      LatLng(pickup.latitude + 0.006, pickup.longitude - 0.006),
      LatLng(pickup.latitude + 0.004, pickup.longitude - 0.004),
      LatLng(pickup.latitude + 0.002, pickup.longitude - 0.002),
      pickup,
    ];
  }

  static List<LatLng> pickupToDropPath(LatLng pickup, LatLng drop) {
    final points = <LatLng>[];
    const steps = 8;
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      points.add(
        LatLng(
          pickup.latitude + (drop.latitude - pickup.latitude) * t,
          pickup.longitude + (drop.longitude - pickup.longitude) * t,
        ),
      );
    }
    return points;
  }

  static double calculateFare(double distanceKm) {
    const baseFare = 50.0;
    const perKmRate = 18.0;

    final fare = baseFare + (distanceKm * perKmRate);

    return double.parse(fare.toStringAsFixed(0));
  }



  static int calculateEtaMinutes(double distanceKm) {

    const averageSpeedKmPerHour = 25.0;

    final minutes = (distanceKm / averageSpeedKmPerHour) * 60;

    return minutes.ceil().clamp(2, 120);
  }
}
