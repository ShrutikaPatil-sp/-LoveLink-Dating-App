import 'package:flutter/material.dart';
import 'dart:async'; // Required for automatic photo scrolling

// =========================================================================
//            ABOUT US PAGE WITH ALL UPDATES
// =========================================================================

class AboutUsPageSimple extends StatefulWidget {
  const AboutUsPageSimple({super.key});

  @override
  State<AboutUsPageSimple> createState() => _AboutUsPageSimpleState();
}

class _AboutUsPageSimpleState extends State<AboutUsPageSimple> {
  // Controller and Timer for automatic photo scrolling
  final PageController _pageController = PageController(initialPage: 0);
  late Timer _timer;
  int _currentPage = 0;
  
  // --- 1. Guide's Information ---
  final String sirName = "Shashi sir"; 
  final List<String> sirPhotos = const [
    "assets/images/masterphoto.jpg",
    "assets/images/masterphoto2.jpg",
    "assets/images/masterphoto3.jpg"
  ];
  
  // --- 2. Team Members' Information ---
  final List<Map<String, String>> teamMembers = const [
    {'name': 'Ayush Mane', 'photo': 'assets/images/ayush.jpg'},
    {'name': 'Rushabh Pawar', 'photo': 'assets/images/rushabh.jpg'},
    {'name': 'Shrutika Patil', 'photo': 'assets/images/shrutika1.jpg'},
     {'name': 'Bhagesh jambagi', 'photo': 'assets/images/bhagesh.jpg'},
    
  ];

  @override
  void initState() {
    super.initState();
    // Only start the timer if there is more than one photo to scroll
    if (sirPhotos.length > 1) {
      _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
        if (_currentPage < sirPhotos.length - 1) {
          _currentPage++;
        } else {
          _currentPage = 0; // Loop back to the first photo
        }
        
        if (_pageController.hasClients) {
          _pageController.animateToPage(
            _currentPage,
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeIn,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    // Stop the timer only if it was initialized
    if (sirPhotos.length > 1 && mounted) {
      _timer.cancel(); 
    }
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About Us'),
      ),
      body: SingleChildScrollView( 
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            
            // --- 🤝 Guide/Supervisor Photo Scroller (Auto-scrolling) ---
            _buildGuidePhotoScroller(context),
            const SizedBox(height: 10),
            Center(
              child: Text(
                'Project Guide: ${sirName}',
                style: const TextStyle(
                  fontSize: 22, 
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 25),

            // --- ✨ Thank You Text Card ---
            _buildThankYouCard(),

            const SizedBox(height: 30),
            const Divider(height: 1, thickness: 1.5, color: Colors.pinkAccent),
            const SizedBox(height: 30),

            // --- 👥 Team Members Section (Grid) ---
            const Text(
              '👥 Our Dedicated Team',
              style: TextStyle(
                fontSize: 22, 
                fontWeight: FontWeight.bold,
                color: Color(0xFFC2185B),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            _buildTeamGrid(),
            
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // --- Helper Widget for Guide's Photo Scroller (PageView.builder) ---
  Widget _buildGuidePhotoScroller(BuildContext context) {
    return Card(
      elevation: 8,
      // Use clipBehavior to make the image respect the card's rounded corners
      clipBehavior: Clip.antiAlias, 
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        // Increased height for proper visibility
        height: 280, 
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ]
        ),
        child: PageView.builder(
          controller: _pageController,
          itemCount: sirPhotos.length,
          onPageChanged: (int index) {
            _currentPage = index; 
          },
          itemBuilder: (context, index) {
            return Image.asset(
              sirPhotos[index],
              fit: BoxFit.contain, // Ensures image covers the container
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade200,
                  child: const Center(
                    child: Text(
                      "Image Not Found. Check pubspec.yaml and file path.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // --- Helper Widget for Thank You Card (English Text) ---
  Widget _buildThankYouCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'A Heartfelt Note of Gratitude',
              style: TextStyle(
                fontSize: 18, 
                fontWeight: FontWeight.bold, 
                color: Colors.pink
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'We extend our sincere thanks to our guide, ${sirName}, for their invaluable mentorship. This project was successfully completed due to their profound knowledge and continuous support. Thank you for your guidance! Also thank you to Akshay sir for guidence and All core2web team leaders and Mentor for supporting us... ',
              style: TextStyle(fontSize: 15, color: Colors.grey.shade800, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper Widget for Team Members Grid ---
  Widget _buildTeamGrid() {
    return GridView.builder(
      shrinkWrap: true, 
      physics: const NeverScrollableScrollPhysics(), 
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, 
        crossAxisSpacing: 20.0,
        mainAxisSpacing: 20.0,
        // Adjusted aspect ratio for taller cards
        childAspectRatio: 0.95, 
      ),
      itemCount: teamMembers.length,
      itemBuilder: (context, index) {
        return _buildMemberCard(teamMembers[index]);
      },
    );
  }

  // --- Widget to build individual member card ---
  Widget _buildMemberCard(Map<String, String> member) {
    return Card(
      elevation: 6, 
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          // Member Avatar
          CircleAvatar(
            // Increased radius for a larger, clearer image
            radius: 55,
            // Fallback for missing photos within CircleAvatar
            backgroundImage: member['photo'] != null 
                ? AssetImage(member['photo']!) 
                : null,
            backgroundColor: Colors.pink.shade50,
            child: member['photo'] == null 
                // Increased icon size to match the larger avatar
                ? const Icon(Icons.person, size: 60, color: Colors.pink) 
                : null,
          ),
          const SizedBox(height: 12),
          // Member Name
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              member['name']!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w700, 
                fontSize: 17,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}