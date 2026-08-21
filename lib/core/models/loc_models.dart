import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class DropLocation extends Equatable {
  final String name;
  final LatLng latLng;

  const DropLocation({required this.name, required this.latLng});

  factory DropLocation.fromMap(Map<String, dynamic> map) {
    return DropLocation(
      name: map['name'] as String,
      latLng: LatLng(map['lat'] as double, map['lng'] as double),
    );
  }

  @override
  List<Object?> get props => [name, latLng];
}

class Driver extends Equatable {
  final String name;
  final String photoUrl;
  final String carModel;
  final String carNumber;
  final double rating;

  const Driver({
    required this.name,
    required this.photoUrl,
    required this.carModel,
    required this.carNumber,
    required this.rating,
  });

  factory Driver.fromMap(Map<String, dynamic> map) {
    return Driver(
      name: map['name'] as String,
      photoUrl: map['photoUrl'] as String,
      carModel: map['carModel'] as String,
      carNumber: map['carNumber'] as String,
      rating: (map['rating'] as num).toDouble(),
    );
  }

  @override
  List<Object?> get props => [name, photoUrl, carModel, carNumber, rating];
}

class RideHistoryItem extends Equatable {
  final String date;
  final String pickup;
  final String drop;
  final double fare;

  const RideHistoryItem({
    required this.date,
    required this.pickup,
    required this.drop,
    required this.fare,
  });

  factory RideHistoryItem.fromMap(Map<String, dynamic> map) {
    return RideHistoryItem(
      date: map['date'] as String,
      pickup: map['pickup'] as String,
      drop: map['drop'] as String,
      fare: (map['fare'] as num).toDouble(),
    );
  }

  @override
  List<Object?> get props => [date, pickup, drop, fare];
}
