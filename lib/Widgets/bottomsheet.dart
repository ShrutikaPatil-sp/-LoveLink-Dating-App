import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:loginpagefordatingapp/View/chat_selection_screen.dart';
import 'package:loginpagefordatingapp/View/favourite_screen.dart';
import 'package:loginpagefordatingapp/View/gaming_screen.dart';
import 'package:loginpagefordatingapp/View/homepage.dart';
import 'package:loginpagefordatingapp/View/profiles_View_Screen.dart';

// const Color _logoAccentColor = Color(0xFF880E4F); 

const double FAB_RADIUS = 30.0;
const double NOTCH_DEPTH = 10.0;
const Color FAB_COLOR = Color(0xFF42A5F5); 
const double EXTRA_BAR_HEIGHT = 15.0;


class _CustomFabPainter extends CustomPainter {
  final double radius; 
  final double notchDepth; 
  final Color barColor;

  _CustomFabPainter({required this.radius, required this.notchDepth, required this.barColor});

  @override
  void paint(Canvas canvas, Size size) {
    final double halfWidth = size.width / 2;
    final double maxNotch = radius + notchDepth;
    // Use the dynamic barColor passed from the widget
    final Paint paint = Paint()..color = barColor..style = PaintingStyle.fill; 

    final Path path = Path();
    path.moveTo(0, 0); 
    path.lineTo(halfWidth - maxNotch * 0.9, 0); 
    path.arcToPoint(
      Offset(halfWidth + maxNotch * 0.9, 0),
      radius: Radius.circular(maxNotch),
      clockwise: false,
    );
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}



class BottomNavigator extends StatefulWidget {
  final Color seedColor;
  final bool isDark;
  final Function(Color) onThemeChange;
  final Function(bool) onModeChange;

  const BottomNavigator({
    super.key,
    required this.seedColor,
    required this.isDark,
    required this.onThemeChange,
    required this.onModeChange, required List likedProfiles, required String currentUserId, String? currentUserEmail,
    //required this.onModeChange, required List likedProfiles,
  });

  @override
  State<BottomNavigator> createState() => _BottomNavigatorState();
}

class _BottomNavigatorState extends State<BottomNavigator> {
  List<Map<String, dynamic>> likedProfiles = [];

  late final List<Widget> _pages;

  int _selectedIndex = 2; 

  final List<Map<String, dynamic>> _navItems = const [
    {'icon': Icons.person_outline, 'label': 'Profile'},
    {'icon': Icons.sports_esports_outlined, 'label': 'Games'},
    {'icon': Icons.home, 'label': 'Home'},
    {'icon': Icons.favorite_border, 'label': 'Liked You'},
    {'icon': Icons.chat_bubble_outline, 'label': 'Chats'},
  ];

  @override
  void initState() {
    super.initState();
    _pages = [
      ProfileViewPage(), 
      GamingScreen(), 
      HomePage(
        seedColor: widget.seedColor,
        likedProfiles: likedProfiles,
        isDark: widget.isDark,
        onModeChange: widget.onModeChange,
      ), // ✅ pass reference
      const FavouriteScreen(likedProfiles: [],),
      // screen to call every chat module 
      ChatSelectionScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      log("Selected Index: $index");
    });
  }

  Widget _buildNavItem(int index) {
    final item = _navItems[index];
    final isSelected = index == _selectedIndex;
    
    // Icon color logic
    final color = isSelected ? Theme.of(context).colorScheme.primary : Colors.grey.shade400;


    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onItemTapped(index),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item['icon'] as IconData, color: color, size: 24),
              Text(
                item['label'] as String,
                style: TextStyle(fontSize: 10, color: color),
              ),
              const SizedBox(height: 5)
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    
    final double customBarHeight = kBottomNavigationBarHeight + NOTCH_DEPTH + EXTRA_BAR_HEIGHT;
    
   
    final double bottomPadding = MediaQuery.of(context).padding.bottom;
    
    final double totalBarHeight = customBarHeight + bottomPadding;

    
    final Color themeBarColor = Theme.of(context).bottomNavigationBarTheme.backgroundColor ?? Theme.of(context).colorScheme.primary;

    return Scaffold(
      body: _pages[_selectedIndex],
      
      floatingActionButton: Container(
        height: 60,
        width: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () => _onItemTapped(2), 
          shape: const CircleBorder(),
          backgroundColor: Colors.transparent, // Let gradient show through
          elevation: 0.0,
          focusElevation: 0,
          hoverElevation: 0,
          highlightElevation: 0,
          child: const Icon(Icons.home, color: Colors.white, size: 30), 
        ),
      ),
      
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      
      bottomNavigationBar: Container(
        color: themeBarColor,
        height: totalBarHeight,
        child: BottomAppBar(
          color: Colors.transparent, 
          elevation: 0,
          notchMargin: 4.0, 
          child: SizedBox(
            height: customBarHeight, 
            child: CustomPaint(
              
              painter: _CustomFabPainter(
                radius: FAB_RADIUS, 
                notchDepth: NOTCH_DEPTH,
                barColor: themeBarColor, 
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: <Widget>[
                  _buildNavItem(0), 
                  _buildNavItem(1),
                  
                  const SizedBox(width: 50), 

                  _buildNavItem(3), 
                  _buildNavItem(4), 
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}