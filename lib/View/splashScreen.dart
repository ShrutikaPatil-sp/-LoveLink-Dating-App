
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:loginpagefordatingapp/Widgets/bottomsheet.dart';
import 'package:loginpagefordatingapp/View/get_started_screen.dart';
import 'dart:math' show pi;

class Splashscreen extends StatefulWidget {
  final Color seedColor;
  final void Function(Color newColor) onThemeChange;

  const Splashscreen({
    super.key,
    required this.seedColor,
    required this.onThemeChange,
  });

  @override
  State<Splashscreen> createState() => _SplashscreenState();
}

class _SplashscreenState extends State<Splashscreen>
    with SingleTickerProviderStateMixin {
  late Color seedColor;
  late AnimationController _mergeController;

  late Animation<double> _slideAnimation;
  late Animation<double> _flipAnimation;
  late Animation<double> _textFadeAnimation;

  static const Color logoAccentColor = Color(0xFF880E4F);
  static const int _animationTotalDurationMs = 5000;

  @override
  void initState() {
    super.initState();

    seedColor = widget.seedColor;

    _mergeController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: _animationTotalDurationMs,
      ),
    )..forward();

    _slideAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _mergeController,
        curve: const Interval(
          0.0,
          0.4,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _flipAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _mergeController,
        curve: const Interval(
          0.4,
          0.8,
          curve: Curves.easeInOut,
        ),
      ),
    );

    _textFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _mergeController,
        curve: const Interval(
          0.0,
          0.4,
          curve: Curves.easeIn,
        ),
      ),
    );

    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    await Future.delayed(
      const Duration(
        milliseconds: _animationTotalDurationMs + 500,
      ),
    );

    final currentUser = FirebaseAuth.instance.currentUser;

    if (!mounted) return;

    if (currentUser != null) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => BottomNavigator(
            seedColor: seedColor,
            isDark: false,
            onThemeChange: widget.onThemeChange,
            onModeChange: (_) {},
            likedProfiles: [],
            currentUserId: currentUser.uid,
          ),
        ),
        (route) => false,
      );
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => GetStartedPage(
            seedColor: seedColor,
            isDark: false,
            onThemeChange: widget.onThemeChange,
            onModeChange: (_) {},
          ),
        ),
        (route) => false,
      );
    }
  }

  @override
  void dispose() {
    _mergeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double logoSize = screenSize.width * 0.9;
    final double screenWidth = screenSize.width;
    final double initialOffset = screenWidth / 2 + logoSize / 2;
    final double bottomPadding = screenSize.height * 0.10;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          Container(
            color: Theme.of(context).scaffoldBackgroundColor,
          ),
          Center(
            child: AnimatedBuilder(
              animation: _mergeController,
              builder: (context, _) {
                final double currentSlideDistance =
                    initialOffset * (1.0 - _slideAnimation.value);

                final double rotationAngle =
                    _flipAnimation.value * pi;

                final Matrix4 transform = Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(rotationAngle);

                return Transform(
                  transform: transform,
                  alignment: FractionalOffset.center,
                  child: Opacity(
                    opacity: _textFadeAnimation.value,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.translate(
                          offset: Offset(-currentSlideDistance, 0),
                          child: ClipRect(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              widthFactor: 0.5,
                              child: Image.asset(
                                "assets/images/splashLoveLink.png",
                                width: logoSize,
                                height: logoSize,
                              ),
                            ),
                          ),
                        ),
                        Transform.translate(
                          offset: Offset(currentSlideDistance, 0),
                          child: ClipRect(
                            child: Align(
                              alignment: Alignment.centerRight,
                              widthFactor: 0.5,
                              child: Image.asset(
                                "assets/images/splashLoveLink.png",
                                width: logoSize,
                                height: logoSize,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: FadeTransition(
              opacity: _textFadeAnimation,
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomPadding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "LoveLink",
                      style: TextStyle(
                        color: logoAccentColor,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Connect Your Heartfelt Matches",
                      style: TextStyle(
                        color: logoAccentColor.withOpacity(0.8),
                        fontSize: 14,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
