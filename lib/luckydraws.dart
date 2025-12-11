import 'dart:math';
import 'package:flutter/material.dart';

class LuckyDrawsPage extends StatefulWidget {
  const LuckyDrawsPage({Key? key}) : super(key: key);

  @override
  State<LuckyDrawsPage> createState() => _LuckyDrawsPageState();
}

// Simple model for each lucky draw
class _LuckyDraw {
  final String title;
  final String period;       // e.g. "Jan 10 – Jan 20"
  final String entranceFee;  // e.g. "₹99"
  final String shortNote;    // small line shown on card
  final String description;  // full description in bottom sheet
  final Color startColor;
  final Color endColor;

  _LuckyDraw({
    required this.title,
    required this.period,
    required this.entranceFee,
    required this.shortNote,
    required this.description,
    required this.startColor,
    required this.endColor,
  });
}

class _LuckyDrawsPageState extends State<LuckyDrawsPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_ConfettiPiece> _pieces = [];

  // ✅ Track which cards are expanded (to show details in list)
  final Set<int> _expandedIndices = <int>{};

  // Sample lucky draws list
  final List<_LuckyDraw> _draws = [
    _LuckyDraw(
      title: 'Sankranti Gold Bonanza',
      period: 'Jan 5 – Jan 15',
      entranceFee: '₹99 per entry',
      shortNote: 'Win 1g gold coin & festive hampers.',
      description:
          'Celebrate Sankranti with our special Gold Bonanza Lucky Draw!\n\n'
          '• Prizes: 1g gold coin, silver gifts, festive gift hampers\n'
          '• Each on-time scheme payment = 1 free entry\n'
          '• You can also buy extra entries at ₹99 each.\n\n'
          'Winners will be announced on Jan 16 via app notification & SMS.',
      startColor: const Color(0xFFFF9800),
      endColor: const Color(0xFFFFC107),
    ),
    _LuckyDraw(
      title: 'Holi Colours Mega Draw',
      period: 'Mar 1 – Mar 10',
      entranceFee: '₹149 per entry',
      shortNote: 'Win smart mixer, home appliances & more.',
      description:
          'Bring colours into your home with our Holi Mega Draw.\n\n'
          '• Prizes: Mixer grinder, air fryer, home decor vouchers\n'
          '• Bonus entries for weekly schemes paid without delay\n'
          '• Special Holi surprise gift for top 10 winners.\n\n'
          'Draw date: Mar 11. Winners will be contacted directly.',
      startColor: const Color(0xFFC21807),
      endColor: const Color(0xFFFF9800),
    ),
    _LuckyDraw(
      title: 'Christmas Surprise Draw',
      period: 'Dec 10 – Dec 24',
      entranceFee: '₹199 per entry',
      shortNote: 'LED TV, mobile phones & gift vouchers.',
      description:
          'Spread the joy of Christmas with our Surprise Draw.\n\n'
          '• Grand prize: LED Smart TV\n'
          '• Other prizes: Smartphones, shopping vouchers, festive hampers\n'
          '• Double entries if you complete full-month payments.\n\n'
          'Winners announced on Dec 25 inside the app.',
      startColor: const Color(0xFF8B0000),
      endColor: const Color(0xFFFFC107),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _generateConfetti();
  }

  void _generateConfetti() {
    final random = Random();
    // Create 60 confetti pieces
    for (int i = 0; i < 60; i++) {
      _pieces.add(
        _ConfettiPiece(
          x: random.nextDouble(), // 0..1, later * screen width
          speed: 0.5 + random.nextDouble(), // 0.5 .. 1.5
          size: 6 + random.nextDouble() * 10, // 6..16
          color: _confettiColors[random.nextInt(_confettiColors.length)],
          phase: random.nextDouble(), // starting offset
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showDrawDetails(_LuckyDraw draw) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.55,
          minChildSize: 0.45,
          maxChildSize: 0.85,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.emoji_events_rounded,
                        color: Color(0xFFC21807),
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          draw.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF8B0000),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Period: ${draw.period}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.currency_rupee_rounded,
                        size: 18,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Entrance fee: ${draw.entranceFee}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      child: Text(
                        draw.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                  'Proceeding to payment (demo only).'),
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
                        child: const Text('Proceed to Pay'),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCongratsSnack() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Best of luck! Your entry is recorded 🎊'),
        backgroundColor: const Color(0xFFC21807),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5DE),
      appBar: AppBar(
        backgroundColor: const Color(0xFFC21807),
        elevation: 0,
        title: const Text(
          'Lucky Draws',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          // Confetti background
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                painter: _ConfettiPainter(
                  pieces: _pieces,
                  progress: _controller.value,
                ),
                size: Size.infinite,
              );
            },
          ),

          // Content on top
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Festival Lucky Draws',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF8B0000),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Join seasonal draws and win exciting gifts, gold coins,\n'
                  'home appliances and festive hampers.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // List of lucky draws with slide & fade animation
              Expanded(
                child: ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  itemCount: _draws.length,
                  itemBuilder: (context, index) {
                    final draw = _draws[index];
                    return _buildLuckyDrawCard(draw, index);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLuckyDrawCard(_LuckyDraw draw, int index) {
    final bool isExpanded = _expandedIndices.contains(index);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 40, end: 0),
      duration: Duration(milliseconds: 450 + index * 80),
      curve: Curves.easeOutCubic,
      builder: (context, offset, child) {
        final opacity = 1 - (offset / 40).clamp(0.0, 1.0);
        return Transform.translate(
          offset: Offset(offset, 0),
          child: Opacity(
            opacity: opacity,
            child: child,
          ),
        );
      },
      child: GestureDetector(
        // ✅ Tap card to "select" and show details in list
        onTap: () {
          setState(() {
            if (isExpanded) {
              _expandedIndices.remove(index);
            } else {
              _expandedIndices.add(index);
            }
          });
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [draw.startColor, draw.endColor],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: draw.startColor.withOpacity(0.25),
                blurRadius: 14,
                spreadRadius: 1,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(1.3),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(19),
            ),
            child: Row(
              children: [
                // Left side: winning cup icon
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [draw.startColor, draw.endColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 12),

                // Middle: details (title always, others only when selected)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        draw.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF8B0000),
                        ),
                      ),
                      if (isExpanded) ...[
                        const SizedBox(height: 4),
                        Text(
                          draw.shortNote,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_month_rounded,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              draw.period,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.currency_rupee_rounded,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              draw.entranceFee,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Right side: Join Now button (same functionality)
                ElevatedButton(
                  onPressed: () {
                    _showDrawDetails(draw);
                    _showCongratsSnack();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC21807),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    elevation: 0,
                  ),
                  child: const Text('Join Now'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== CONFETTI HELPERS ====================

final List<Color> _confettiColors = const [
  Color(0xFFFFC107),
  Color(0xFFFF9800),
  Color(0xFFC21807),
  Color(0xFF4CAF50),
  Color(0xFF03A9F4),
  Color(0xFFE91E63),
];

class _ConfettiPiece {
  final double x; // 0..1 (percentage of width)
  final double speed; // falling speed multiplier
  final double size;
  final Color color;
  final double phase; // starting offset 0..1

  _ConfettiPiece({
    required this.x,
    required this.speed,
    required this.size,
    required this.color,
    required this.phase,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiPiece> pieces;
  final double progress; // 0..1 from animation controller

  _ConfettiPainter({
    required this.pieces,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    for (int i = 0; i < pieces.length; i++) {
      final p = pieces[i];

      // y position loops from top to bottom
      final double t = (progress * p.speed + p.phase) % 1.0;
      final double xPos = p.x * size.width;
      final double yPos = t * size.height;

      paint.color = p.color;

      // Draw small rotated rectangle like colour paper
      final rect = Rect.fromCenter(
        center: Offset(xPos, yPos),
        width: p.size,
        height: p.size * 1.8,
      );

      final angle = (i * 30 + progress * 360) * pi / 180.0;
      canvas.save();
      canvas.translate(rect.center.dx, rect.center.dy);
      canvas.rotate(angle);
      canvas.translate(-rect.center.dx, -rect.center.dy);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.pieces != pieces;
  }
}
