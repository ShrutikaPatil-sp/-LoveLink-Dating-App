import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Filter extends StatefulWidget {
  const Filter({super.key});

  @override
  State<Filter> createState() => _FilterState();
}

RangeValues _currentrangevalage = const RangeValues(18, 60);
String _selectgender = "Female";

class _FilterState extends State<Filter> {
  List<String> Interests = [
    "Traveling",
    "Cooking",
    "Hiking",
    "Yoga",
    "Gaming",
    "Movies",
    "Music",
    "Photography",
    "Pets",
    "Anime",
    "Comedy",
    "Fiction",
    "Cricket"
  ];

  List<String> SelectedInterests = [];
  String _selectedZodiac = "";
  List<Map<String, dynamic>> filteredPeople = [];

  Future<void> applyFilters() async {
    try {
      Query query = FirebaseFirestore.instance.collection('users');

      if (_selectgender.isNotEmpty) {
        query = query.where('gender', isEqualTo: _selectgender);
      }

      final snapshot = await query.get();

      int parseInt(dynamic value) {
        if (value == null) return 0;
        if (value is int) return value;
        if (value is double) return value.toInt();
        if (value is String) return int.tryParse(value) ?? 0;
        return 0;
      }

      List<Map<String, dynamic>> allProfiles = [];

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        List<String> interestsList = [];
        final interestsField = data['interests'];
        if (interestsField is Map) {
          for (var v in interestsField.values) {
            if (v is List) {
              interestsList.addAll(v.whereType<String>().map((e) => e.trim()));
            } else if (v is String) {
              interestsList.add(v.trim());
            }
          }
        } else if (interestsField is List) {
          interestsList = interestsField.whereType<String>().toList();
        }

        allProfiles.add({
          'uid': doc.id,
          'name': data['name'] ?? 'Unknown',
          'age': parseInt(data['age']),
          'gender': data['gender'] ?? '',
          'zodiac': data['zodiac'] ?? '',
          'interests': interestsList,
          'image': data['profilePhoto'] ??
              data['image'] ??
              'https://cdn-icons-png.flaticon.com/512/149/149071.png',
        });
      }

      filteredPeople = allProfiles.where((person) {
        final int age = person["age"] ?? 0;
        final List interests = person["interests"] ?? [];
        final String zodiac = (person["zodiac"] ?? "").toString();

        bool ageMatch = age >= _currentrangevalage.start.toInt() &&
            age <= _currentrangevalage.end.toInt();

        bool interestMatch = SelectedInterests.isEmpty ||
            interests.any((interest) => SelectedInterests.contains(interest));

        bool zodiacMatch =
            _selectedZodiac.isEmpty || zodiac == _selectedZodiac;

        return ageMatch && interestMatch && zodiacMatch;
      }).toList();

      log("✅ Filtered People Count: ${filteredPeople.length}");
      Navigator.pop(context, filteredPeople);
    } catch (e) {
      log("❌ Error filtering: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Filters",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Age Range
            Row(
              children: [
                const Text("Age Range",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                const Spacer(),
                Text(
                  "${_currentrangevalage.start.round()} - ${_currentrangevalage.end.round()}",
                  style: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 15),
                )
              ],
            ),
            RangeSlider(
              values: _currentrangevalage,
              min: 18,
              max: 60,
              activeColor: themeColor,
              inactiveColor: Colors.grey.shade400,
              onChanged: (values) {
                setState(() {
                  _currentrangevalage = values;
                });
              },
            ),

            const SizedBox(height: 25),
            const Text("Show Me",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: [
                _genderOption("Female", Icons.female, themeColor),
                _genderOption("Male", Icons.male, themeColor),
                _genderOption("Other", Icons.transgender, themeColor),
              ],
            ),

            const SizedBox(height: 25),
            const Text("Zodiac Sign",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: [
                "Aries",
                "Taurus",
                "Gemini",
                "Cancer",
                "Leo",
                "Virgo",
                "Libra",
                "Scorpio",
                "Sagittarius",
                "Capricorn",
                "Aquarius",
                "Pisces"
              ].map((zodiac) {
                final isSelected = _selectedZodiac == zodiac;
                return ChoiceChip(
                  label: Text(zodiac),
                  selected: isSelected,
                  selectedColor: themeColor,
                  backgroundColor: Colors.grey.shade100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black),
                  onSelected: (_) {
                    setState(() {
                      _selectedZodiac = isSelected ? "" : zodiac;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 25),
            const Text("Interests",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 10,
              children: Interests.map((interest) {
                final isSelected = SelectedInterests.contains(interest);
                return FilterChip(
                  label: Text(interest),
                  selected: isSelected,
                  selectedColor: themeColor,
                  backgroundColor: Colors.grey.shade100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black),
                  onSelected: (_) {
                    setState(() {
                      if (isSelected) {
                        SelectedInterests.remove(interest);
                      } else {
                        SelectedInterests.add(interest);
                      }
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 35),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: applyFilters,
                child: const Text("Apply Filters",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _genderOption(String gender, IconData icon, Color themeColor) {
    final isSelected = _selectgender == gender;
    return ChoiceChip(
      avatar: Icon(
        icon,
        color: isSelected ? Colors.white : Colors.black54,
      ),
      label: Text(gender),
      selected: isSelected,
      selectedColor: themeColor,
      backgroundColor: Colors.grey.shade100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      labelStyle:
          TextStyle(color: isSelected ? Colors.white : Colors.black87),
      onSelected: (_) {
        setState(() {
          _selectgender = gender;
        });
      },
    );
  }
}
