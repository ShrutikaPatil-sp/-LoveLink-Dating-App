import 'package:flutter/material.dart';
import 'package:loginpagefordatingapp/View/MemoryFlipGame.dart';
import 'package:loginpagefordatingapp/View/WouldYouRatherGame.dart';
import 'Spin_bottle.dart';
import 'flames_Game.dart';

class GamingScreen extends StatefulWidget {
  const GamingScreen({super.key});

  @override
  State<GamingScreen> createState() => _GamingScreenState();
}

class _GamingScreenState extends State<GamingScreen>
    with SingleTickerProviderStateMixin {
  final List<Map> gamelist = const [
    {
      'imageUrl': "https://play-lh.googleusercontent.com/uif9mSAO8Q6xylyDwtzRuJgBRTV8CIeJPmQhCswddotoYMfO1OoJPUHn_VP3w64Q7Q",
      'gamename': "Memory Flip Game",
    },
    {
      'imageUrl':
          "https://play-lh.googleusercontent.com/-e2Rr1lTjQjYmcoLQkC3ZvIvBb4qfuQJycVlt3qhN-L8CdbLYdCT4hz8BQVqTwHyQz4",
      'gamename': "Spin Bottle",
    },
    {
      'imageUrl':
          "https://tse4.mm.bing.net/th/id/OIP.wKrYUhJgiTsLxOzltcxE6gAAAA?pid=Api&P=0&h=180",
      'gamename': "FLAMES",
    },
    {
      'imageUrl': "https://tse1.mm.bing.net/th/id/OIP.nkOo6FClJzHVSfurqvGsEgHaEc?pid=Api&P=0&h=180",
      'gamename': "Would You Rather?",
    },
    {
      'imageUrl': "https://cdn-icons-png.flaticon.com/512/4711/4711200.png",
      'gamename': "Compatibility Quiz",
    },
    {
      'imageUrl': "https://cdn-icons-png.flaticon.com/512/3086/3086811.png",
      'gamename': "This or That",
    },
  ];

  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [colorScheme.primary, colorScheme.secondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: const Text(
            "Games & Fun 🎲",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              fontSize: 24,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          itemCount: gamelist.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.75,
          ),
          itemBuilder: (context, index) {
            final game = gamelist[index];

            // Staggered slide & fade animation
            final animation = Tween<Offset>(
              begin: const Offset(0, 0.15), // Softer, more premium slide distance
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: Interval(
                  index / gamelist.length,
                  1.0,
                  curve: Curves.easeOutBack,
                ),
              ),
            );

            final fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _animationController,
                curve: Interval(
                  index / gamelist.length,
                  1.0,
                  curve: Curves.easeOut,
                ),
              ),
            );

            return SlideTransition(
              position: animation,
              child: FadeTransition(
                opacity: fadeAnimation,
                child: _buildGameCard(context, game, colorScheme, theme),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildGameCard(
    BuildContext context,
    Map game,
    ColorScheme colorScheme,
    ThemeData theme,
  ) {
    double scale = 1.0;

    return StatefulBuilder(
      builder: (context, setState) {
        return GestureDetector(
          onTapDown: (_) => setState(() => scale = 0.95),
          onTapUp: (_) {
            setState(() => scale = 1.0);
            _handlePlay(context, game['gamename']);
          },
          onTapCancel: () => setState(() => scale = 1.0),
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOutBack,
            child: Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.primary.withOpacity(0.15),
                    blurRadius: 15,
                    spreadRadius: 2,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 5,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      child: Image.network(
                        game['imageUrl'],
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                game["gamename"],
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [colorScheme.primary, colorScheme.secondary],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: colorScheme.primary.withOpacity(0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                )
                              ],
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: () => _handlePlay(context, game['gamename']),
                              child: const Text(
                                "PLAY",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _handlePlay(BuildContext context, String gamename) {
    if (gamename == "Memory Flip Game") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MemoryFlipGame()),
      );
    } else if (gamename == "Spin Bottle") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SpinTheBottleGame()),
      );
    } else if (gamename == "FLAMES") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FlamesAnimatedGame()),
      );
    } else if (gamename == "Would You Rather?") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const WouldYouRatherGame()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Coming soon!")),
      );
    }
  }
}