
// HomePage.dart

import 'dart:io';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:loginpagefordatingapp/View/aboutuspage.dart';
import 'package:loginpagefordatingapp/View/ai_chat_screen.dart';
import 'package:loginpagefordatingapp/View/date_scheduler_screen.dart';
import 'package:loginpagefordatingapp/View/dating_videos_page.dart';
import 'package:loginpagefordatingapp/View/event.dart';
import 'package:loginpagefordatingapp/View/favourite_screen.dart';
import 'package:loginpagefordatingapp/View/loginScreen.dart';
import 'package:loginpagefordatingapp/View/dashbord.dart';
import 'package:loginpagefordatingapp/View/profile_page2.dart';
import 'package:loginpagefordatingapp/View/profiles_View_Screen.dart';
import 'package:loginpagefordatingapp/services/location_service.dart';

import 'package:lottie/lottie.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:loginpagefordatingapp/View/filter.dart' as userfilter;
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatefulWidget {
  final Color seedColor;
  final List<Map<String, dynamic>> likedProfiles;
  final bool isDark;
  final Function(bool) onModeChange;

  const HomePage({
    super.key,
    required this.seedColor,
    required this.likedProfiles,
    required this.isDark,
    required this.onModeChange,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final CardSwiperController controller = CardSwiperController();

  List<Map<String, dynamic>> _profiles = [];

  Map<String, dynamic>? _currentUserLocation;

  final LocationService _locationService = LocationService();

  // --------------------------------------------------
  // IMAGE DISPLAY - LOCAL STORAGE AND NETWORK
  // --------------------------------------------------

  Widget buildProfileImage(
    String? imagePath, {
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
  }) {
    Widget placeholder() {
      return Container(
        color: Colors.grey.shade200,
        alignment: Alignment.center,
        child: const Icon(
          Icons.person,
          size: 90,
          color: Colors.grey,
        ),
      );
    }

    if (imagePath == null || imagePath.trim().isEmpty) {
      return placeholder();
    }

    final path = imagePath.trim();

    // Old Firebase/network image URL
    if (path.startsWith('http://') ||
        path.startsWith('https://')) {
      return Image.network(
        path,
        fit: fit,
        width: width,
        height: height,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          return const Center(
            child: CircularProgressIndicator(),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          log('Network profile image failed: $error');
          return placeholder();
        },
      );
    }

    // Local phone storage image
    final file = File(path);

    return FutureBuilder<bool>(
      future: file.exists(),
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.data == true) {
          return Image.file(
            file,
            fit: fit,
            width: width,
            height: height,
            errorBuilder: (context, error, stackTrace) {
              log('Local profile image failed: $error');
              return placeholder();
            },
          );
        }

        log('Local image file does not exist: $path');

        return placeholder();
      },
    );
  }

  // --------------------------------------------------
  // SWIPE FUNCTION
  // --------------------------------------------------

  bool _onSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
  ) {
    if (_profiles.isEmpty ||
        previousIndex < 0 ||
        previousIndex >= _profiles.length) {
      return true;
    }

    final profile = _profiles[previousIndex];

    final currentUser = FirebaseAuth.instance.currentUser;

    if (direction == CardSwiperDirection.right &&
        currentUser != null) {
      widget.likedProfiles.add(profile);

      log("Liked List ${widget.likedProfiles}");

      FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get()
          .then((snapshot) async {
        if (snapshot.exists) {
          final currentUserData = snapshot.data()!;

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
            'profilePhoto':
                currentUserData['profilePhoto'] ??
                    currentUserData['image'] ??
                    '',
            'interests':
                currentUserData['interests'] ?? [],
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

          final requestData = {
            'senderId': currentUser.uid,
            'receiverId': profile["uid"],
            'status': 'pending',
            'timestamp': FieldValue.serverTimestamp(),
          };

          final requestRef = await FirebaseFirestore.instance
              .collection('connection_requests')
              .add(requestData);

          await FirebaseFirestore.instance
              .collection('users')
              .doc(profile["uid"])
              .collection('notifications')
              .doc(requestRef.id)
              .set({
            ...requestData,
            'notificationType': 'connection_request',
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "Connection request sent to ${profile["name"]}!",
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      });
    }

    return true;
  }

  // --------------------------------------------------
  // TAG WIDGET
  // --------------------------------------------------

  Widget buildTag(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: Theme.of(context)
              .colorScheme
              .primary
              .withOpacity(0.5),
        ),
        color: Theme.of(context)
            .colorScheme
            .primary
            .withOpacity(0.1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // INIT STATE
  // --------------------------------------------------

  @override
  void initState() {
    super.initState();

    _initLocation();
    _loadProfiles();
  }

  // --------------------------------------------------
  // LOCATION
  // --------------------------------------------------

  Future<void> _initLocation() async {
    try {
      await _locationService.updateUserLocation();

      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .get();

        if (mounted) {
          setState(() {
            _currentUserLocation = doc.data()?['lastLocation'];
          });
        }
      }
    } catch (e) {
      log("Location init failed: $e");
    }
  }

  // --------------------------------------------------
  // LOAD PROFILES
  // --------------------------------------------------

  Future<void> _loadProfiles() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) return;

      final currentUserDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      final currentUserGender = currentUserDoc
          .data()?['gender']
          ?.toString()
          .trim()
          .toLowerCase();

      final snapshot =
          await FirebaseFirestore.instance.collection('users').get();

      List<String> extractInterests(
        Map<String, dynamic>? interestsData,
      ) {
        if (interestsData == null) return [];

        List<String> allInterests = [];

        interestsData.forEach((key, value) {
          if (value is List && value.isNotEmpty) {
            allInterests.addAll(
              value.map((v) => v.toString()),
            );
          } else if (value is String &&
              value.trim().isNotEmpty) {
            allInterests.add(value.trim());
          } else if (value is Map) {
            for (var v in value.values) {
              if (v is String && v.trim().isNotEmpty) {
                allInterests.add(v.trim());
              }
            }
          }
        });

        return allInterests;
      }

      final profiles = snapshot.docs
          // Do not show the logged-in user's own card.
          .where((doc) => doc.id != currentUser.uid)
          .where((doc) {
        final data = doc.data();

        final gender =
            data['gender']?.toString().trim().toLowerCase() ?? '';

        if (currentUserGender == 'male') {
          return gender == 'female';
        }

        if (currentUserGender == 'female') {
          return gender == 'male';
        }

        return true;
      }).map((doc) {
        final data = doc.data();

        List<String> interestsList = [];

        final interestsData = data['interests'];

        if (interestsData is Map<String, dynamic>) {
          interestsList = extractInterests(interestsData);
        } else if (interestsData is List) {
          interestsList =
              interestsData.map((e) => e.toString()).toList();
        }

        List<String> photos = [];

        final galleryField = data['galleryPhotos'];

        if (galleryField != null) {
          if (galleryField is List) {
            photos =
                galleryField.map((e) => e.toString()).toList();
          } else if (galleryField is String) {
            photos = [galleryField];
          }
        }

        String profileImg =
            (data["profilePhoto"] ?? "").toString().trim();

        if (profileImg.isEmpty) {
          profileImg = (data["image"] ?? "").toString().trim();
        }

        if (profileImg.isEmpty && photos.isNotEmpty) {
          profileImg = photos.first.trim();
        }

        return {
          "uid": doc.id,
          "name": data["name"] ?? "Unknown",
          "age": data["age"] ?? 0,
          "gender": data["gender"] ?? "N/A",
          "interests": interestsList,
          "photos": photos,
          "image": profileImg,
          "aboutYourself": data["aboutYourself"] ?? {},
          "partnerPreferences": data["partnerPreferences"] ?? {},
          "lastLocation": data["lastLocation"],
        };
      }).toList();

      if (!mounted) return;

      setState(() {
        _profiles = List<Map<String, dynamic>>.from(profiles);
      });

      log("Successfully loaded ${_profiles.length} cross-gender profiles.");

      for (var p in _profiles) {
        log(
          "Debug - Profile: ${p['name']} | Image: ${p['image']}",
        );
      }
    } catch (e) {
      log("Error loading profiles from Firebase: $e");
    }
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: buildCombinedDrawer(context),

      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.secondary,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: const Text(
            "LoveLink",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              fontSize: 24,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.filter_list,
              color: Theme.of(context).colorScheme.primary,
              size: 28,
            ),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const userfilter.Filter(),
                ),
              );

              if (result != null && mounted) {
                setState(() {
                  _profiles =
                      List<Map<String, dynamic>>.from(result);
                });
              }
            },
          ),
        ],
      ),

      // --------------------------------------------------
      // HOME BODY
      // --------------------------------------------------

      body: _profiles.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Lottie.asset(
                    'assets/animations/hearts.json',
                    width: 200,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No more profiles around you',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Check back later or change filters',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          : Stack(
              children: [
                CardSwiper(
                  controller: controller,
                  cardsCount: _profiles.length,
                  isLoop: false,
                  numberOfCardsDisplayed:
                      _profiles.length < 2 ? 1 : 2,
                  backCardOffset: const Offset(0, 40),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  allowedSwipeDirection:
                      const AllowedSwipeDirection.only(
                    left: true,
                    right: true,
                  ),
                  onSwipe: _onSwipe,
                  onEnd: () {
                    setState(() => _profiles.clear());
                  },

                  cardBuilder: (
                    context,
                    index,
                    percentX,
                    percentY,
                  ) {
                    final profile = _profiles[index];

                    return Hero(
                      tag: 'profile_${profile['uid']}',
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  DetailedProfilePage(profile: profile),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(25),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                // Profile Background Image
                                Builder(
                                  builder: (context) {
                                    final imagePath =
                                        (profile["image"] ?? "")
                                            .toString()
                                            .trim();

                                    return buildProfileImage(
                                      imagePath,
                                      width: double.infinity,
                                      height: double.infinity,
                                    );
                                  },
                                ),

                                // Gradient Overlay
                                Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.transparent,
                                        Colors.black87,
                                      ],
                                      stops: [0, 0.6, 1],
                                    ),
                                  ),
                                ),

                                // User Information
                                Positioned(
                                  bottom: 25,
                                  left: 20,
                                  right: 20,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              "${profile["name"]}, ${profile["age"]}",
                                              style: GoogleFonts.poppins(
                                                fontSize: 28,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.verified,
                                            color: Colors.blueAccent,
                                            size: 22,
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 5),

                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on_outlined,
                                            color: Colors.white70,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              _locationService
                                                  .getDistanceString(
                                                profile['lastLocation']
                                                    ?['latitude'],
                                                profile['lastLocation']
                                                    ?['longitude'],
                                                _currentUserLocation,
                                              ),
                                              style: GoogleFonts.inter(
                                                color: Colors.white70,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 12),

                                      Wrap(
                                        spacing: 8,
                                        children:
                                            (profile["interests"] as List)
                                                .take(3)
                                                .map((interest) {
                                          return Container(
                                            padding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white24,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: Colors.white38,
                                              ),
                                            ),
                                            child: Text(
                                              interest,
                                              style: GoogleFonts.inter(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),

                                // Swipe Indicators
                                if (percentX > 10)
                                  Positioned(
                                    top: 50,
                                    left: 30,
                                    child: Transform.rotate(
                                      angle: -0.3,
                                      child: _swipeStamp(
                                        "LIKE",
                                        Colors.green,
                                      ),
                                    ),
                                  ),

                                if (percentX < -10)
                                  Positioned(
                                    top: 50,
                                    right: 30,
                                    child: Transform.rotate(
                                      angle: 0.3,
                                      child: _swipeStamp(
                                        "NOPE",
                                        Colors.red,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                // Bottom Action Buttons
                Positioned(
                  bottom: 50,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _actionButton(
                        Icons.close,
                        Colors.red,
                        () => controller.swipe(
                          CardSwiperDirection.left,
                        ),
                      ),
                      _actionButton(
                        Icons.favorite,
                        Colors.green,
                        () => controller.swipe(
                          CardSwiperDirection.right,
                        ),
                        isLarge: true,
                      ),
                      _actionButton(
                        Icons.star,
                        Colors.blue,
                        () {},
                      ),
                    ],
                  ),
                ),
              ],
            ),

      // --------------------------------------------------
      // CHATBOT BUTTON
      // --------------------------------------------------

      floatingActionButton: Container(
        height: 70,
        width: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.blueAccent.withOpacity(0.5),
              blurRadius: 25,
              spreadRadius: 3,
            ),
          ],
        ),
        child: FloatingActionButton(
          heroTag: 'chatBotFab',
          backgroundColor: Colors.white,
          shape: const CircleBorder(),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const AIChatScreen(),
              ),
            );
          },
          child: ClipOval(
            child: Padding(
              padding: const EdgeInsets.all(6.0),
              child: Lottie.asset(
                'assets/animations/E V E.json',
                width: 70,
                height: 70,
                repeat: true,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // DRAWER
  // --------------------------------------------------

  Drawer buildCombinedDrawer(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Drawer(
        child: Center(
          child: Text("Not signed in"),
        ),
      );
    }

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.75,
      child: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final userData =
              snapshot.data!.data() as Map<String, dynamic>?;

          final String name =
              userData?['name'] ?? currentUser.displayName ?? "User";

          final String email = currentUser.email ?? "";

          final String? profilePhoto =
              userData?['profilePhoto']?.toString() ??
                  userData?['image']?.toString();

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              UserAccountsDrawerHeader(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.secondary,
                      Theme.of(context).colorScheme.primary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),

                accountName: Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),

                accountEmail: Text(email),

                // Local profile image in drawer
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: ClipOval(
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      child: buildProfileImage(
                        profilePhoto,
                        width: 60,
                        height: 60,
                      ),
                    ),
                  ),
                ),
              ),

              // Notifications
              ListTile(
                leading: const Icon(
                  Icons.notifications_active,
                  color: Colors.orangeAccent,
                ),
                title: const Text(
                  "Notifications",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          FavouriteScreen(likedProfiles: []),
                    ),
                  );
                },
              ),

              // Date Tips & Videos
              ListTile(
                leading: const Icon(
                  Icons.video_collection,
                  color: Colors.deepPurple,
                ),
                title: const Text(
                  "Date Tips & Videos",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DatingVideosPage(),
                    ),
                  );
                },
              ),

              // View Profile
              ListTile(
                leading: const Icon(
                  Icons.person_outline,
                  color: Colors.blueAccent,
                ),
                title: const Text(
                  "View Profile",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProfileViewPage(),
                    ),
                  );
                },
              ),

              // About Us
              ListTile(
                leading: const Icon(
                  Icons.info_outline,
                  color: Colors.tealAccent,
                ),
                title: const Text(
                  "About Us",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AboutUsPageSimple(),
                    ),
                  );
                },
              ),

              // Events
              ListTile(
                leading: const Icon(
                  Icons.event_available,
                  color: Colors.greenAccent,
                ),
                title: const Text(
                  "Events",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EventsPage(),
                    ),
                  );
                },
              ),

              const Divider(),

              // Theme Toggle
              SwitchListTile(
                secondary: Icon(
                  widget.isDark
                      ? Icons.dark_mode
                      : Icons.light_mode,
                  color: widget.isDark
                      ? Colors.purpleAccent
                      : Colors.orangeAccent,
                ),
                title: const Text(
                  "Dark Mode",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                value: widget.isDark,
                onChanged: (value) {
                  widget.onModeChange(value);
                },
              ),

              const Divider(),

              // Logout
              ListTile(
                leading: const Icon(
                  Icons.logout,
                  color: Colors.redAccent,
                ),
                title: const Text(
                  "Logout",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () async {
                  try {
                    await FirebaseAuth.instance.signOut();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Logged out successfully'),
                      ),
                    );

                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (Route<dynamic> route) => false,
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Logout failed: $e'),
                      ),
                    );
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }

  // --------------------------------------------------
  // SWIPE STAMP
  // --------------------------------------------------

  Widget _swipeStamp(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color,
          width: 4,
        ),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          color: color,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // ACTION BUTTON
  // --------------------------------------------------

  Widget _actionButton(
    IconData icon,
    Color color,
    VoidCallback onTap, {
    bool isLarge = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: isLarge ? 75 : 60,
        width: isLarge ? 75 : 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: color,
          size: isLarge ? 35 : 28,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // SECTION WIDGET
  // --------------------------------------------------

  Widget _buildSection(String title, List<Widget> tags) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: tags,
          ),
        ],
      ),
    );
  }
}
