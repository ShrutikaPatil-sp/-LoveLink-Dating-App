import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class DetailedProfilePage extends StatelessWidget {
  final Map<String, dynamic> profile;

  const DetailedProfilePage({super.key, required this.profile});

  // --- Like Profile Function ---
  Future<void> _likeProfile(BuildContext context) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null || profile["uid"] == null) return;

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (userDoc.exists) {
        final currentUserData = userDoc.data()!;

        await FirebaseFirestore.instance
            .collection('users')
            .doc(profile["uid"])
            .collection('likedBy')
            .doc(currentUser.uid)
            .set({
          'uid': currentUser.uid,
          'name': currentUserData['name'] ?? 'Unknown',
          'age': currentUserData['age'] ?? 0,
          'gender': currentUserData['gender'] ?? 'N/A',
          'profilePhoto': currentUserData['profilePhoto'] ??
              currentUserData['image'] ??
              'https://cdn-icons-png.flaticon.com/512/149/149071.png',
          'interests': currentUserData['interests'] ?? [],
          'timestamp': FieldValue.serverTimestamp(),
        });

        await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .collection('likesGiven')
            .doc(profile["uid"])
            .set({
          'uid': profile["uid"],
          'name': profile["name"],
          'profilePhoto': profile["image"],
          'timestamp': FieldValue.serverTimestamp(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile liked ❤"),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  // --- Report User Function ---
  Future<void> _reportUser(BuildContext context) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null || profile["uid"] == null) return;

    final reasons = [
      'Fake profile',
      'Inappropriate photos',
      'Spam or scam activity',
      'Harassment or bullying',
      'Other',
    ];

    String? selectedReason;

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Report Account",
                    style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  ...reasons.map((reason) => RadioListTile<String>(
                    title: Text(reason, style: GoogleFonts.inter()),
                    value: reason,
                    groupValue: selectedReason,
                    activeColor: Colors.redAccent,
                    onChanged: (v) => setState(() => selectedReason = v),
                  )),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: selectedReason == null ? null : () async {
                      await FirebaseFirestore.instance.collection('reports').add({
                        'reportedUserId': profile["uid"],
                        'reportedBy': currentUser.uid,
                        'reason': selectedReason,
                        'timestamp': FieldValue.serverTimestamp(),
                      });
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reported successfully.")));
                    },
                    child: Text("Submit Report", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final List<String> gallery = List<String>.from(profile['photos'] ?? []);
    final List<String> interests = List<String>.from(profile['interests'] ?? []);

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // --- Header with Image ---
          SliverAppBar(
            expandedHeight: 500,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    profile['image'] ?? 'https://cdn-icons-png.flaticon.com/512/149/149071.png',
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                        stops: [0.6, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 30,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              "${profile['name']}, ${profile['age']}",
                              style: GoogleFonts.poppins(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.verified, color: Colors.blueAccent, size: 24),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, color: Colors.white70, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              profile['location'] ?? 'Unknown location',
                              style: GoogleFonts.inter(color: Colors.white70, fontSize: 16),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            leading: IconButton(
              icon: const CircleAvatar(backgroundColor: Colors.black26, child: Icon(Icons.arrow_back, color: Colors.white)),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const CircleAvatar(backgroundColor: Colors.black26, child: Icon(Icons.more_horiz, color: Colors.white)),
                onPressed: () => _reportUser(context),
              ),
              const SizedBox(width: 10),
            ],
          ),

          // --- Profile Details ---
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // About Section
                  _buildTitle("About Me"),
                  Text(
                    profile['bio'] ?? "Looking for a meaningful connection and someone to share adventures with!",
                    style: GoogleFonts.inter(fontSize: 16, height: 1.6, color: Colors.black87),
                  ),
                  const SizedBox(height: 35),

                  // About Details Grid
                  if (profile['aboutYourself'] != null) ...[
                    _buildTitle("Essentials"),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: (profile['aboutYourself'] as Map).values.map((v) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(v.toString(), style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                      )).toList(),
                    ),
                    const SizedBox(height: 35),
                  ],

                  // Interests
                  if (interests.isNotEmpty) ...[
                    _buildTitle("Interests"),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: interests.map((i) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: theme.colorScheme.primary.withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(i, style: GoogleFonts.inter(color: theme.colorScheme.primary, fontWeight: FontWeight.w600)),
                      )).toList(),
                    ),
                    const SizedBox(height: 35),
                  ],

                  // Gallery
                  if (gallery.isNotEmpty) ...[
                    _buildTitle("Photos"),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: gallery.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.8,
                      ),
                      itemBuilder: (context, index) => ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.network(gallery[index], fit: BoxFit.cover),
                      ),
                    ),
                  ],

                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _actionBtn(Icons.close, Colors.red, () => Navigator.pop(context)),
            const SizedBox(width: 20),
            _actionBtn(Icons.favorite, Colors.green, () => _likeProfile(context), isLarge: true),
            const SizedBox(width: 20),
            _actionBtn(Icons.star, Colors.blue, () {}),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        title,
        style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _actionBtn(IconData icon, Color color, VoidCallback onTap, {bool isLarge = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: isLarge ? 75 : 65,
        width: isLarge ? 75 : 65,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Icon(icon, color: color, size: isLarge ? 35 : 28),
      ),
    );
  }
}