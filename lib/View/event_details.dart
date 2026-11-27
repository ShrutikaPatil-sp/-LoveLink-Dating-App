// event_details_page.dart
import 'package:flutter/material.dart';
import 'package:loginpagefordatingapp/View/enroll_screen.dart';

class EventDetailsPage extends StatelessWidget {
  final String eventId;
  final String name;
  final DateTime? startDate;
  final DateTime? endDate;
  final String description;
  final int seats;
  final String imageUrl;

  const EventDetailsPage({
    super.key,
    required this.eventId,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.description,
    required this.seats,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final dateText = startDate != null && endDate != null
        ? '${_formatDate(startDate!)} - ${_formatDate(endDate!)}'
        : 'Date TBD';

    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Event link copied to clipboard! 🌟")),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E88E5), Color(0xFF64B5F6), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Full Image Header
              Container(
                height: 320,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1E88E5), Color(0xFF42A5F5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _errorImage(),
                        )
                      : _errorImage(),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Event Title
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Date & Seats
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, color: Color(0xFF1E88E5), size: 20),
                        const SizedBox(width: 8),
                        Text(
                          dateText,
                          style: const TextStyle(fontSize: 16, color: Color(0xFF1E88E5), fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        _seatsBadge(seats),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Description Box
                    _descriptionBox(description),
                    const SizedBox(height: 32),

                    // ENROLL BUTTON (BLUE!)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: seats > 0
                            ? () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EnrollFormPage(eventName: name, eventId: eventId),
                                  ),
                                )
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E88E5),
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          elevation: 10,
                          shadowColor: Colors.blue.withOpacity(0.4),
                        ),
                        child: Text(
                          seats > 0 ? "Enroll Now" : "Sold Out",
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _errorImage() => Container(
        color: Colors.blue.shade50,
        child: Icon(Icons.event, size: 100, color: Colors.blue.shade300),
      );

  Widget _seatsBadge(int seats) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1E88E5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '$seats Seats Left',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
        ),
      );

  Widget _descriptionBox(String text) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.blue.shade200),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.7),
        ),
      );

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
}