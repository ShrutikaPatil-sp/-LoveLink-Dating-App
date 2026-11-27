import 'package:flutter/material.dart';
import 'package:loginpagefordatingapp/View/loginScreen.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:lottie/lottie.dart';

class GetStartedPage extends StatefulWidget {
  final Color seedColor;
  final bool isDark;
  final Function(Color) onThemeChange;
  final Function(bool) onModeChange;

  const GetStartedPage({
    super.key,
    required this.seedColor,
    required this.isDark,
    required this.onThemeChange,
    required this.onModeChange,
  });

  @override
  State<GetStartedPage> createState() => _GetStartedPageState();
}

class _GetStartedPageState extends State<GetStartedPage> {
  final PageController _controller = PageController();
  int currentIndex = 0;

  final List<String> images = [
    "assets/animations/Couple date.json",
    "assets/animations/Online chat.json",
    "assets/animations/Valentine's Day (1).json",
  ];

  void _nextPage() {
    if (currentIndex == images.length - 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  /// ✅ Asset widget using MediaQuery instead of fixed height
  Widget _buildAssetWidget(String path) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double h = (screenHeight * 0.34).clamp(140.0, 300.0);

    final bool isLottie = path.toLowerCase().endsWith('.json');

    if (isLottie) {
      return Lottie.asset(
        path,
        height: h,
        fit: BoxFit.contain,
      );
    } else {
      return Image.asset(
        path,
        height: h,
        fit: BoxFit.contain,
      );
    }
  }

  String _getTitle(int index) {
    return [
      "Meet. Date. Fall in Love",
      "Chat. Connect. Chemistry",
      "Find Your Perfect Match"
    ][index];
  }

  String _getSubtitle(int index) {
    return [
      "Turn your chats into real dates and create unforgettable memories together.",
      "Start real conversations, build genuine connections, and let sparks turn into something special.",
      "Discover amazing people nearby who share your vibes and dreams. Your next great story starts here."
    ][index];
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double headerFontSize = (screenWidth * 0.06).clamp(20.0, 30.0);
    final double titleFontSize = (screenWidth * 0.055).clamp(18.0, 26.0);
    final double subtitleFontSize = (screenWidth * 0.04).clamp(14.0, 18.0);
    final double buttonFontSize = (screenWidth * 0.045).clamp(15.0, 20.0);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF4FC3F7),
              Color(0xFF81D4FA),
              Color(0xFFE3F2FD),
              Color(0xFFFFFFFF),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(height: (screenHeight * 0.03).clamp(12.0, 28.0)),

              Text(
                "Welcome to Lovelink",
                style: TextStyle(
                  fontSize: headerFontSize,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(height: (screenHeight * 0.02).clamp(8.0, 20.0)),

              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (index) {
                    setState(() => currentIndex = index);
                  },
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          padding: EdgeInsets.symmetric(
                            horizontal: (screenWidth * 0.1).clamp(20.0, 64.0),
                            vertical: 8,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: (constraints.maxHeight - 16).clamp(0.0, double.infinity),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _buildAssetWidget(images[index]),

                                SizedBox(height: (screenHeight * 0.025).clamp(10.0, 24.0)),

                                Text(
                                  _getTitle(index),
                                  style: TextStyle(
                                    fontSize: titleFontSize,
                                    fontWeight: FontWeight.bold,
                                    color: const Color.fromARGB(255, 20, 194, 207),
                                  ),
                                  textAlign: TextAlign.center,
                                ),

                                SizedBox(height: (screenHeight * 0.015).clamp(6.0, 16.0)),

                                Text(
                                  _getSubtitle(index),
                                  style: TextStyle(
                                    fontSize: subtitleFontSize,
                                    color: Colors.black.withValues(alpha: 0.7),
                                    height: 1.5,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              SmoothPageIndicator(
                controller: _controller,
                count: images.length,
                effect: const ExpandingDotsEffect(
                  dotHeight: 10,
                  dotWidth: 10,
                ),
              ),

              SizedBox(height: (screenHeight * 0.03).clamp(12.0, 28.0)),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: (screenWidth * 0.12).clamp(24.0, 120.0)),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: SizedBox(
                    width: double.infinity,
                    height: (screenHeight * 0.065).clamp(48.0, 58.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        elevation: 6,
                        backgroundColor: const Color.fromARGB(255, 119, 239, 248),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: _nextPage,
                      child: Text(
                        currentIndex == images.length - 1 ? "Get Started" : "Next",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: buttonFontSize,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: (screenHeight * 0.04).clamp(16.0, 36.0)),
            ],
          ),
        ),
      ),
    );
  }
}