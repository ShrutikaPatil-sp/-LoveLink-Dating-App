// events_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:animate_do/animate_do.dart';
import 'package:loginpagefordatingapp/View/event_details.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});
  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E88E5), Color(0xFF64B5F6), Colors.white],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            "Upcoming Events",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 22),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1E88E5), Color(0xFF42A5F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('events').orderBy('start_date').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) return _buildErrorState();
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return _buildEmptyState();

            final events = snapshot.data!.docs;

            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final doc = events[index];
                final data = doc.data() as Map<String, dynamic>;
                final eventId = doc.id;

                return FadeInUp(
                  duration: Duration(milliseconds: 400 + (index * 80)),
                  child: _buildEventCard(
                    context: context,
                    eventId: eventId,
                    name: data['name'] ?? 'Event',
                    startDate: (data['start_date'] as Timestamp?)?.toDate(),
                    endDate: (data['end_date'] as Timestamp?)?.toDate(),
                    description: data['description'] ?? '',
                    seats: data['seats'] ?? 0,
                    imageUrl: data['image_url'] ?? '',
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildEventCard({
    required BuildContext context,
    required String eventId,
    required String name,
    required DateTime? startDate,
    required DateTime? endDate,
    required String description,
    required int seats,
    required String imageUrl,
  }) {
    final dateText = startDate != null && endDate != null
        ? '${_formatDate(startDate)} - ${_formatDate(endDate)}'
        : 'Date TBD';

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EventDetailsPage(
            eventId: eventId,
            name: name,
            startDate: startDate,
            endDate: endDate,
            description: description,
            seats: seats,
            imageUrl: imageUrl,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.blue.shade100, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                      child: imageUrl.isNotEmpty
                          ? Image.network(
                              imageUrl,
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _placeholder(),
                            )
                          : _placeholder(),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E88E5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$seats Seats',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16, color: Color(0xFF1E88E5)),
                          const SizedBox(width: 6),
                          Text(
                            dateText,
                            style: const TextStyle(fontSize: 14, color: Color(0xFF1E88E5), fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        description,
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              _iconButton(Icons.favorite_border, Colors.redAccent),
                              const SizedBox(width: 16),
                              _iconButton(Icons.share_outlined, Colors.blueAccent),
                            ],
                          ),
                          Text(
                            _timeAgo(startDate),
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
        height: 200,
        color: Colors.blue.shade50,
        child: Icon(Icons.event, size: 60, color: Colors.blue.shade300),
      );

  Widget _iconButton(IconData icon, Color color) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: color),
      );

  String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

  String _timeAgo(DateTime? d) {
    if (d == null) return 'Soon';
    final diff = d.difference(DateTime.now()).abs();
    if (diff.inDays > 0) return '${diff.inDays}d away';
    if (diff.inHours > 0) return '${diff.inHours}h away';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m away';
    return 'Now';
  }

  Widget _buildEmptyState() => Center(
        child: FadeIn(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.event_busy, size: 90, color: Colors.blue.shade300),
              const SizedBox(height: 24),
              const Text(
                "No Events Yet",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
              const SizedBox(height: 12),
              Text(
                "Admin is planning something exciting!",
                style: TextStyle(color: Colors.blue.shade600, fontSize: 15),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Icon(Icons.auto_awesome, size: 40, color: Colors.orange.shade400),
            ],
          ),
        ),
      );

  Widget _buildErrorState() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off, size: 60, color: Colors.redAccent),
            const SizedBox(height: 16),
            const Text("Connection Error", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Text("Please check your internet", style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
}