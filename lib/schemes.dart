// lib/schemes.dart
import 'dart:math';
import 'package:flutter/material.dart';

class SchemesPage extends StatefulWidget {
  const SchemesPage({Key? key}) : super(key: key);

  @override
  State<SchemesPage> createState() => _SchemesPageState();
}

class _SchemesPageState extends State<SchemesPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_BgBalloon> _bgBalloons;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(); // gentle continuous wobble

    _generateBackgroundBalloons();
  }

  void _generateBackgroundBalloons() {
    final random = Random();
    _bgBalloons = [];

    // Generate a bulk of random background balloons
    for (int i = 0; i < 22; i++) {
      _bgBalloons.add(
        _BgBalloon(
          x: random.nextDouble(), // 0..1 of width
          y: 0.2 + random.nextDouble() * 0.6, // 0.2..0.8 of height (avoid app bar/footer)
          size: 40 + random.nextDouble() * 40, // 40..80
          color: _balloonColors[random.nextInt(_balloonColors.length)],
          phase: random.nextDouble() * 2 * pi,
          speed: 0.6 + random.nextDouble() * 0.6, // 0.6..1.2
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showSchemeDetails(String schemeType) {
    String title = "";
    String duration = "";
    String amount = "";
    String description = "";

    if (schemeType == "Daily Scheme") {
      title = "Daily Savings Scheme";
      duration = "Duration: 30 days (flexible)";
      amount = "Minimum Daily Amount: ₹50";
      description =
          "Perfect for small, consistent savings. Pay a small amount every day "
          "and redeem the collected amount at the end of the scheme period "
          "for jewellery, appliances or festive shopping.";
    } else if (schemeType == "Monthly Scheme") {
      title = "Monthly Savings Scheme";
      duration = "Duration: 12 months";
      amount = "Minimum Monthly Amount: ₹1000";
      description =
          "Ideal for planning bigger purchases. Pay once every month, get bonus "
          "rewards on on-time payments and use the matured amount for gold, "
          "home appliances or special occasions.";
    } else {
      title = "Yearly Savings Scheme";
      duration = "Duration: 1 year";
      amount = "Minimum Yearly Amount: ₹10,000";
      description =
          "Best for long-term goals like weddings, home upgrades or investments. "
          "Save once a year, earn attractive benefits and redeem for high-value "
          "products or gold.";
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF8B0000),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded,
                        size: 18, color: Color(0xFFC21807)),
                    const SizedBox(width: 8),
                    Text(
                      duration,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.savings_rounded,
                        size: 18, color: Color(0xFFC21807)),
                    const SizedBox(width: 8),
                    Text(
                      amount,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  "Benefits:",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF8B0000),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "• On-time payment rewards\n"
                  "• Eligible for special festival offers\n"
                  "• Easy tracking inside the app",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              'Proceeding with $schemeType enrollment ⚡'),
                          backgroundColor: const Color(0xFFC21807),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC21807),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text("Proceed to Join"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final skyColor = const Color(0xFFFFF5DE);

    return Scaffold(
      backgroundColor: skyColor,
      appBar: AppBar(
        backgroundColor: const Color(0xFFC21807),
        elevation: 0,
        title: const Text(
          'Savings Schemes',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final height = constraints.maxHeight;
          final width = constraints.maxWidth;

          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Stack(
                children: [
                  // Decorative background random balloons
                  for (final bg in _bgBalloons)
                    _buildBackgroundBalloon(bg, width, height),

                  // Decorative soft circles
                  Positioned(
                    top: 40,
                    left: -30,
                    child: _softCircle(80, Colors.white.withOpacity(0.35)),
                  ),
                  Positioned(
                    top: 100,
                    right: -20,
                    child: _softCircle(60, Colors.white.withOpacity(0.35)),
                  ),

                  // Title / instructions
                  Positioned(
                    top: 24,
                    left: 16,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: const [
                        Text(
                          'Choose Your Scheme',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF8B0000),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Tap on a balloon to view the scheme details',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  // Main 3 interactive balloons (center area)
                  _buildMainBalloon(
                    width: width,
                    height: height,
                    xFraction: 0.2,
                    yFraction: 0.55,
                    color: const Color(0xFFFFC1E3), // light pink
                    label: 'Daily Scheme',
                    wobblePhase: 0.0,
                  ),
                  _buildMainBalloon(
                    width: width,
                    height: height,
                    xFraction: 0.5,
                    yFraction: 0.50,
                    color: const Color(0xFFB3E5FC), // sky blue
                    label: 'Monthly Scheme',
                    wobblePhase: 1.3,
                  ),
                  _buildMainBalloon(
                    width: width,
                    height: height,
                    xFraction: 0.8,
                    yFraction: 0.57,
                    color: const Color(0xFFFFE0B2), // light orange
                    label: 'Yearly Scheme',
                    wobblePhase: 2.5,
                  ),

                  // Footer hint
                  Positioned(
                    bottom: 18,
                    left: 0,
                    right: 0,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.touch_app_rounded,
                            size: 20, color: Color(0xFFC21807)),
                        SizedBox(height: 4),
                        Text(
                          'Tap on Daily / Monthly / Yearly balloons to select a scheme',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _softCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  // Background decorative balloon (non-clickable)
  Widget _buildBackgroundBalloon(
      _BgBalloon b, double width, double height) {
    final t = _controller.value;

    // Small random bobbing, not full vertical travel
    final dx = sin(t * b.speed * 2 * pi + b.phase) * 10;
    final dy = cos(t * b.speed * 2 * pi + b.phase) * 10;

    final double xPos = b.x * width + dx;
    final double yPos = b.y * height + dy;

    return Positioned(
      left: xPos - b.size / 2,
      top: yPos - b.size / 2,
      child: Opacity(
        opacity: 0.35,
        child: Column(
          children: [
            Container(
              width: 1.5,
              height: b.size * 0.8,
              color: Colors.grey.shade300,
            ),
            Container(
              width: b.size,
              height: b.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withOpacity(0.9),
                    b.color,
                  ],
                  center: const Alignment(-0.3, -0.4),
                  radius: 0.8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Main clickable balloons
  Widget _buildMainBalloon({
    required double width,
    required double height,
    required double xFraction,
    required double yFraction,
    required Color color,
    required String label,
    required double wobblePhase,
  }) {
    final t = _controller.value;
    final wobbleX = sin(t * 2 * pi + wobblePhase) * 8;
    final wobbleY = cos(t * 2 * pi + wobblePhase) * 6;

    const double balloonSize = 100;

    final double xPos = width * xFraction + wobbleX;
    final double yPos = height * yFraction + wobbleY;

    return Positioned(
      left: xPos - balloonSize / 2,
      top: yPos - balloonSize / 2,
      child: GestureDetector(
        onTap: () => _showSchemeDetails(label),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 2,
              height: 48,
              color: Colors.grey.shade500,
            ),
            Container(
              width: balloonSize,
              height: balloonSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.16),
                    blurRadius: 12,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withOpacity(0.95),
                    color,
                  ],
                  center: const Alignment(-0.3, -0.4),
                  radius: 0.9,
                ),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    label, // full name inside balloon
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF8B0000),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Background balloon model
class _BgBalloon {
  final double x;
  final double y;
  final double size;
  final Color color;
  final double phase;
  final double speed;

  _BgBalloon({
    required this.x,
    required this.y,
    required this.size,
    required this.color,
    required this.phase,
    required this.speed,
  });
}

final List<Color> _balloonColors = [
  const Color(0xFFFFC1E3), // light pink
  const Color(0xFFB3E5FC), // sky blue
  const Color(0xFFFFE0B2), // light orange
  const Color(0xFFC8E6C9), // soft green
  const Color(0xFFD1C4E9), // soft purple
];
