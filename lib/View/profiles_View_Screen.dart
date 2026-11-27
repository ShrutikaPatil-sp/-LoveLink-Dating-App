
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shimmer/shimmer.dart';
import 'EditProfilePage.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfileViewPage extends StatefulWidget {
  const ProfileViewPage({super.key});

  @override
  State<ProfileViewPage> createState() => _ProfileViewPageState();
}

class _ProfileViewPageState extends State<ProfileViewPage> {
  Map<String, dynamic>? userData;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        if (!mounted) return;
        setState(() {
          error = "No user logged in.";
          loading = false;
        });
        return;
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!mounted) return;

      if (snapshot.exists) {
        setState(() {
          userData = snapshot.data();
          loading = false;
        });
      } else {
        setState(() {
          error = "Profile not found.";
          loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  // Display local image or an old network image.
  Widget _buildImage(
    String? imagePath, {
    BoxFit fit = BoxFit.cover,
    Widget? fallback,
  }) {
    final defaultWidget = fallback ??
        const Center(
          child: Icon(Icons.person, size: 80, color: Colors.grey),
        );

    if (imagePath == null || imagePath.trim().isEmpty) {
      return defaultWidget;
    }

    final path = imagePath.trim();

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        fit: fit,
        errorBuilder: (_, __, ___) => defaultWidget,
      );
    }

    final file = File(path);

    return FutureBuilder<bool>(
      future: file.exists(),
      builder: (context, snapshot) {
        if (snapshot.data == true) {
          return Image.file(
            file,
            fit: fit,
            errorBuilder: (_, __, ___) => defaultWidget,
          );
        }

        return defaultWidget;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final primaryGradient = LinearGradient(
      colors: [
        theme.colorScheme.primary,
        theme.colorScheme.secondary,
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    if (loading) {
      return Scaffold(body: _buildFullShimmer());
    }

    if (error != null || userData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Profile")),
        body: Center(
          child: Text(
            error ?? "Profile not found.",
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    String? avatarPath =
        userData!['profilePhoto']?.toString();

    if (avatarPath == null || avatarPath.isEmpty) {
      avatarPath = userData!['image']?.toString();
    }

    final List<String> photos =
        (userData!['galleryPhotos'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            [];

    final dynamic rawInterests = userData!['interests'];

    final Map<String, dynamic> interests =
        rawInterests is Map
            ? Map<String, dynamic>.from(rawInterests)
            : {};

    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: _loadUserData,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 380,
              backgroundColor: Colors.white,
              elevation: 0,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: primaryGradient,
                      ),
                    ),

                    Positioned.fill(
                      child: Hero(
                        tag: 'profile_image',
                        child: _buildImage(
                          avatarPath,
                          fallback: const Center(
                            child: Icon(
                              Icons.person,
                              size: 100,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),

                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black87,
                          ],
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
                              Flexible(
                                child: Text(
                                  userData!['name'] ?? 'Unknown',
                                  style: GoogleFonts.poppins(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                userData!['age']?.toString() ?? '',
                                style: GoogleFonts.poppins(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.work_outline,
                                color: Colors.white70,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                userData!['profession'] ??
                                    'Not specified',
                                style: GoogleFonts.inter(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                IconButton(
                  icon: const CircleAvatar(
                    backgroundColor: Colors.white24,
                    child: Icon(
                      Icons.edit,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  onPressed: () async {
                    final updated = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProfilePage(
                          userData: userData!,
                        ),
                      ),
                    );

                    if (updated == true) {
                      _loadUserData();
                    }
                  },
                ),
                const SizedBox(width: 10),
              ],
            ),

            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 30,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle("Bio"),

                    Text(
                      userData!['bio'] ??
                          "No bio available yet. Add one to show your personality!",
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        height: 1.6,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 35),

                    _buildSectionTitle("The Basics"),

                    _buildInfoRow(
                      Icons.location_on_outlined,
                      "Lives in",
                      userData!['location'] ?? "Unknown",
                    ),

                    _buildInfoRow(
                      Icons.person_outline,
                      "Gender",
                      userData!['gender'] ?? "N/A",
                    ),

                    const SizedBox(height: 35),

                    if (interests.isNotEmpty) ...[
                      _buildSectionTitle("Interests"),

                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: interests.values
                            .expand((list) {
                              if (list is List) {
                                return list.map((e) => e.toString());
                              }
                              return [list.toString()];
                            })
                            .map((interest) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary
                                      .withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: theme.colorScheme.primary
                                        .withOpacity(0.15),
                                  ),
                                ),
                                child: Text(
                                  interest,
                                  style: GoogleFonts.inter(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              );
                            })
                            .toList(),
                      ),

                      const SizedBox(height: 35),
                    ],

                    if (photos.isNotEmpty) ...[
                      _buildSectionTitle("Gallery"),

                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: photos.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.8,
                        ),
                        itemBuilder: (context, index) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: _buildImage(
                              photos[index],
                              fallback: Container(
                                color: Colors.grey.shade100,
                                child: const Icon(Icons.broken_image),
                              ),
                            ),
                          );
                        },
                      ),
                    ],

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Text(
            "$label: ",
            style: GoogleFonts.inter(
              color: Colors.grey.shade600,
              fontSize: 16,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        children: [
          Container(height: 380, color: Colors.white),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 100,
                    height: 25,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 15),
                  Container(
                    width: double.infinity,
                    height: 100,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 30),
                  Container(
                    width: 120,
                    height: 25,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 60,
                        height: 60,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
