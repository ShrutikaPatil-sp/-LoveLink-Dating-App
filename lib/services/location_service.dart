import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LocationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Determine the current position of the device.
  /// When the location services are not enabled or permissions are denied
  /// the `Future` will return an error.
  Future<Position?> getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    // When we reach here, permissions are granted and we can
    // continue accessing the position of the device.
    return await Geolocator.getCurrentPosition();
  }

  /// Update user location in Firestore
  Future<void> updateUserLocation() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final position = await getCurrentPosition();
    if (position == null) return;

    await _firestore.collection('users').doc(user.uid).update({
      'lastLocation': {
        'latitude': position.latitude,
        'longitude': position.longitude,
      },
      'lastLocationUpdate': FieldValue.serverTimestamp(),
    });
  }

  /// Calculate distance between two points in miles
  double calculateDistance(double startLat, double startLng, double endLat, double endLng) {
    double distanceInMeters = Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
    return distanceInMeters / 1609.34; // Convert to miles
  }

  /// Get human-readable distance string
  String getDistanceString(double? otherLat, double? otherLng, Map<String, dynamic>? currentUserLocation) {
    if (otherLat == null || otherLng == null || currentUserLocation == null) {
      return "Nearby";
    }

    double currentLat = currentUserLocation['latitude'];
    double currentLng = currentUserLocation['longitude'];

    double distance = calculateDistance(currentLat, currentLng, otherLat, otherLng);

    if (distance < 1) {
      return "Less than a mile away";
    } else {
      return "${distance.toStringAsFixed(1)} miles away";
    }
  }
}
