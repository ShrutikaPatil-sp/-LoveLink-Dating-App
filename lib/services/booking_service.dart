import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Save booking into Firestore under 'dates' collection
  Future<void> saveBooking({
    required Map<String, dynamic> place,
    required String userA,
    required String userB,
    required String dateTimeIso,
    int partySize = 2,
    String notes = '',
    String status = 'booked',
  }) async {
    final id = _firestore.collection('dates').doc().id;
    final payload = {
      'id': id,
      'place': place,
      'userA': userA,
      'userB': userB,
      'date_time': dateTimeIso,
      'party_size': partySize,
      'notes': notes,
      'status': status,
      'created_at': FieldValue.serverTimestamp(),
    };
    await _firestore.collection('dates').doc(id).set(payload);
  }

  /// Reserve a date slot and return a human-readable confirmation status.
  static Future<String> reserve(String place, String date, String time) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
      await BookingService().saveBooking(
        place: {'name': place},
        userA: userId,
        userB: '',
        dateTimeIso: '$date $time',
      );
      return 'Booking confirmed at $place on $date at $time!';
    } catch (e) {
      return 'Failed to confirm booking: $e';
    }
  }
}
