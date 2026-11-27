import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'booking_summary.dart';
import '../services/places_service.dart';

class DateSchedulerScreen extends StatefulWidget {
  const DateSchedulerScreen({super.key, required String partnerId, required String partnerName});

  @override
  State<DateSchedulerScreen> createState() => _DateSchedulerScreenState();
}

class _DateSchedulerScreenState extends State<DateSchedulerScreen> {
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = const TimeOfDay(hour: 19, minute: 0);
  String activity = 'Movie';
  String? selectedPlace;
  List<String> places = [];

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked =
        await showTimePicker(context: context, initialTime: selectedTime);
    if (picked != null) setState(() => selectedTime = picked);
  }

  Future<void> _loadPlaces() async {
    places = await PlacesService.getNearbyPlaces(activity);
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEE, MMM d, yyyy').format(selectedDate);
    final timeStr = selectedTime.format(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Plan a Date"),
        backgroundColor: Colors.pinkAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.date_range),
                  label: const Text("Date"),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.access_time),
                  label: const Text("Time"),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButton<String>(
              value: activity,
              items: ['Movie', 'Dinner', 'Cafe', 'Concert']
                  .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                  .toList(),
              onChanged: (val) {
                setState(() => activity = val!);
                _loadPlaces();
              },
            ),
            const SizedBox(height: 16),
            Text("Date: $dateStr  •  Time: $timeStr"),
            const Divider(),
            const Text("Choose a place:"),
            ...places.map((p) => RadioListTile<String>(
                  title: Text(p),
                  value: p,
                  groupValue: selectedPlace,
                  onChanged: (val) => setState(() => selectedPlace = val),
                )),
            const Spacer(),
            ElevatedButton(
              onPressed: selectedPlace == null
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookingSummaryScreen(
                            place: selectedPlace!,
                            date: dateStr,
                            time: timeStr,
                          ),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent,
                foregroundColor: Colors.white,
              ),
              child: const Text("Confirm Booking"),
            )
          ],
        ),
      ),
    );
  }
}
