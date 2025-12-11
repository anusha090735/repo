// lib/games.dart
import 'dart:math';
import 'package:flutter/material.dart';

class GamesPage extends StatefulWidget {
  const GamesPage({Key? key}) : super(key: key);

  @override
  State<GamesPage> createState() => _GamesPageState();
}

class _GamesPageState extends State<GamesPage> {
  late Future<void> _gameReadyFuture;
  late Stream<int> _numberStream;

  final int _targetNumber = 7;
  int _score = 0;
  int _rounds = 0;
  int? _lastLockedNumber;

  @override
  void initState() {
    super.initState();

    // FutureBuilder: simulate loading the game (2 seconds)
    _gameReadyFuture = Future.delayed(const Duration(seconds: 2));

    // StreamBuilder: emits random numbers every 800ms
    _numberStream = Stream<int>.periodic(
      const Duration(milliseconds: 800),
      (_) => Random().nextInt(9) + 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFDD0),
      appBar: AppBar(
        title: const Text("Games"),
        backgroundColor: const Color(0xFFC21807),
      ),

      // FutureBuilder is here ↓
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: FutureBuilder<void>(
          future: _gameReadyFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  CircularProgressIndicator(color: Color(0xFFC21807)),
                  SizedBox(height: 16),
                  Text(
                    "Loading Game...",
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF8B0000),
                    ),
                  ),
                ],
              );
            }

            // Game UI after loading finishes
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildGameHeader(),
                const SizedBox(height: 20),
                _buildScoreRow(),
                const SizedBox(height: 20),

                if (_lastLockedNumber != null)
                  Text(
                    "Last Locked: $_lastLockedNumber",
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),

                const SizedBox(height: 20),

                Expanded(
                  child: StreamBuilder<int>(
                    stream: _numberStream,
                    builder: (context, snapshot) {
                      final number = snapshot.data ?? 1;

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Current Number",
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                          const SizedBox(height: 10),

                          _buildNumberBox(number),

                          const SizedBox(height: 24),
                          _buildLockButton(number),

                          const SizedBox(height: 10),
                          const Text(
                            "Match the target number to gain score!",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // UI COMPONENTS BELOW ----------------------------------

  Widget _buildGameHeader() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const Text(
              "Lucky Number Game",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF8B0000),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Target Number: $_targetNumber",
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildInfoChip("Score", "$_score", Icons.stars_rounded),
        _buildInfoChip("Rounds", "$_rounds", Icons.refresh_rounded),
      ],
    );
  }

  Widget _buildNumberBox(int number) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFC21807), Color(0xFFFF9800)],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      alignment: Alignment.center,
      child: Text(
        "$number",
        style: const TextStyle(
          fontSize: 48,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildLockButton(int number) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _lastLockedNumber = number;
          _rounds++;

          if (number == _targetNumber) {
            _score++;
          } else if (_score > 0) {
            _score--;
          }
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFC21807),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: const Text(
        "Lock Number",
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildInfoChip(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Color(0xFFC21807).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Color(0xFFC21807)),
          const SizedBox(width: 6),
          Text(
            "$label: $value",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF8B0000),
            ),
          ),
        ],
      ),
    );
  }
}
