import 'package:flutter/material.dart';
import '../services/booking_service.dart';

class BookingSummaryScreen extends StatefulWidget {
  final String place;
  final String date;
  final String time;

  const BookingSummaryScreen(
      {super.key, required this.place, required this.date, required this.time});

  @override
  State<BookingSummaryScreen> createState() => _BookingSummaryScreenState();
}

class _BookingSummaryScreenState extends State<BookingSummaryScreen> {
  String status = "Processing your booking...";

  @override
  void initState() {
    super.initState();
    _confirmBooking();
  }

  Future<void> _confirmBooking() async {
    final result =
        await BookingService.reserve(widget.place, widget.date, widget.time);
    if (!mounted) return;
    setState(() => status = result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Booking Summary"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            status,
            style: const TextStyle(fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
