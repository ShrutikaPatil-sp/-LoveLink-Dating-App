import 'package:flutter/material.dart';
import 'package:loginpagefordatingapp/View/signupScreen.dart';
import 'package:loginpagefordatingapp/Widgets/bottomsheet.dart';
import '../main.dart';
import '../services/firebase_auth_service.dart';
import 'dart:math' as math;
import 'package:loginpagefordatingapp/Widgets/customSnackbar.dart'; // ✅ import your snackbar

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final emailController = TextEditingController();
  final passController = TextEditingController();
  bool loading = false;

  late AnimationController _fadeController;
  late Animation<double> _fadeIn;
  late AnimationController _waveController;
  late AnimationController _heartController;
  late AnimationController _buttonPulse;

  void login() async {
    setState(() => loading = true);
    try {
      final user = await AuthService().signIn(
        emailController.text.trim(),
        passController.text.trim(),
      );

      if (user != null) {
        // ✅ Success Snackbar
        Customsnackbar().showCustomSnackBar(
          context,
          "Login Successful!",
          bgColor: Colors.green,
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder:
                (_) => BottomNavigator(
  seedColor: Colors.blue,
  isDark: false,
  onThemeChange: (Color color) =>
      MyApp.setThemeColor(context, color),
  onModeChange: (bool darkMode) {},
  likedProfiles: [],
  currentUserEmail: user.email,
  currentUserId: user.uid,
),
          ),
        );
      } else {
        Customsnackbar().showCustomSnackBar(
          context,
          "Invalid credentials. Try again.",
          bgColor: Colors.red,
        );
      }
    } catch (e) {
      // ✅ Error Snackbar
      Customsnackbar().showCustomSnackBar(
        context,
        e.toString(),
        bgColor: Colors.red,
      );
    }
    setState(() => loading = false);
  }

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _fadeIn = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _fadeController.forward();

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 27),
    )..repeat();
    _buttonPulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _waveController.dispose();
    _heartController.dispose();
    _buttonPulse.dispose();
    emailController.dispose();
    passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FadeTransition(
        opacity: _fadeIn,
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _heartController,
              builder: (context, _) {
                final t = _heartController.value;
                return CustomPaint(
                  painter: FloatingHeartsPainter(t),
                  child: Container(),
                );
              },
            ),

            SingleChildScrollView(
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _waveController,
                    builder: (context, _) {
                      return ClipPath(
                        clipper: MovingWaveClipper(_waveController.value),
                        child: Container(
                          width: double.infinity,
                          height: 300,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Theme.of(context).colorScheme.primary,
                                Theme.of(context).colorScheme.secondary,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                "LoveLink",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 44,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                "Reconnect with Love 💞",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  Padding(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      children: [
                        const Text(
                          "Welcome Back",
                          style: TextStyle(
                            color: Color(0xFF444444),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 30),
                        _inputField("Email", emailController, false),
                        const SizedBox(height: 15),
                        _inputField("Password", passController, true),
                        const SizedBox(height: 30),

                        ScaleTransition(
                          scale: Tween(begin: 0.98, end: 1.05).animate(
                            CurvedAnimation(
                              parent: _buttonPulse,
                              curve: Curves.easeInOut,
                            ),
                          ),
                          child: ElevatedButton(
                            onPressed: loading ? null : login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                              minimumSize: const Size(double.infinity, 50),
                              elevation: 6,
                            ),
                            child:
                                loading
                                    ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                    : const Text(
                                      "LOGIN",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        TextButton(
                          onPressed:
                              () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SignupScreen(),
                                ),
                              ),
                          child: Text(
                            "Don't have an account? Sign Up",
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputField(
    String hint,
    TextEditingController controller,
    bool obscure,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFAFBD).withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}

// 🌊 Moving pastel wave clipper
class MovingWaveClipper extends CustomClipper<Path> {
  final double animationValue;
  MovingWaveClipper(this.animationValue);

  @override
  Path getClip(Size size) {
    final path = Path();
    final double waveHeight = 10;
    final double speed = animationValue * 2 * math.pi;

    path.lineTo(0, size.height - 60);
    for (double i = 0; i <= size.width; i++) {
      path.lineTo(
        i,
        size.height -
            60 +
            math.sin((i / size.width * 2 * math.pi) + speed) * waveHeight,
      );
    }
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant MovingWaveClipper oldClipper) =>
      oldClipper.animationValue != animationValue;
}

// 💗 Floating pastel hearts painter
class FloatingHeartsPainter extends CustomPainter {
  final double t;
  FloatingHeartsPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final pastelColors = [
      const Color(0xFFFD297B),
      const Color(0xFFFF655B),
      const Color(0xFFFF4B8B),
      const Color(0xFFFF8B94),
    ];

    for (int i = 0; i < 10; i++) {
      final speed = 0.15 + (i % 3) * 0.05;
      final x = (i * 80 + math.sin(t * 2 * math.pi + i) * 40) % size.width;
      final y =
          (size.height -
              ((t * size.height * speed + i * 150) % (size.height + 150)));
      final heartSize = 28.0 + 5 * math.sin(t * 2 * math.pi + i);

      final color = pastelColors[i % pastelColors.length];
      final path = _createHeartPath(Offset(x, y), heartSize);
      final paint =
          Paint()
            ..color = color.withOpacity(0.8)
            ..style = PaintingStyle.fill;

      canvas.drawPath(path, paint);
    }
  }

  Path _createHeartPath(Offset center, double size) {
    final Path path = Path();
    final double half = size / 2;

    path.moveTo(center.dx, center.dy);
    path.cubicTo(
      center.dx - half,
      center.dy - half,
      center.dx - size,
      center.dy + half / 2,
      center.dx,
      center.dy + size,
    );
    path.cubicTo(
      center.dx + size,
      center.dy + half / 2,
      center.dx + half,
      center.dy - half,
      center.dx,
      center.dy,
    );
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant FloatingHeartsPainter oldDelegate) =>
      oldDelegate.t != t;
}
