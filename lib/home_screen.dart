import 'dart:ui';
import 'package:flutter/material.dart';
import 'games/puzzle8/puzzle8_screen.dart';
import 'games/nqueens/nqueens_screen.dart';
import 'games/demonmonk/demonmonk_screen.dart';
import 'core/ui/particle_background.dart';
import 'games/waterjug/waterjug_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // ================= HELP GUIDE =================
  void showHelpGuide(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFF101623),
      title: const Text(
        "🎮 AI Games World – Game Guide",
        style: TextStyle(color: Colors.white),
      ),
      content: const SingleChildScrollView(
        child: Text(
          "🧩 8 Puzzle\n"
          "Goal:\n"
          "Arrange the tiles in order from 1 → 8.\n\n"
          "Rules:\n"
          "• Only tiles next to the empty space can move.\n"
          "• Try solving in minimum moves.\n"
          "• Use heuristics like Manhattan distance.\n"
          "• Auto Solve shows AI solving using search algorithms.\n\n"

          "👑 N Queens\n"
          "Goal:\n"
          "Place N queens so none attack each other.\n\n"
          "Rules:\n"
          "• Queens cannot share row, column, or diagonal.\n"
          "• Board size can vary (4–12 queens).\n"
          "• AI solver uses backtracking.\n\n"

          "🔥 Demon & Monk (Missionaries & Cannibals)\n"
          "Goal:\n"
          "Move all monks and demons across the river safely.\n\n"
          "Rules:\n"
          "• Boat holds maximum 2 characters.\n"
          "• Demons must NEVER outnumber monks on any side.\n"
          "• If demons outnumber monks, monks are eaten.\n"
          "• Find the correct crossing sequence.\n"
          "• Auto Solve shows the optimal solution.\n\n"

          "💧 Water Jug Problem\n"
          "Goal:\n"
          "Measure exactly 2 liters using a 4L and 3L jug.\n\n"
          "Allowed Actions:\n"
          "• Fill a jug completely.\n"
          "• Empty a jug.\n"
          "• Pour water from one jug to another.\n\n"
          "Rules:\n"
          "• Jugs cannot exceed their capacity.\n"
          "• Stop when one jug contains the target amount.\n"
          "• AI solver demonstrates the optimal solution.\n\n"

          "⭐ Tip:\n"
          "Try solving manually first, then watch the AI Auto Solver!",
          style: TextStyle(color: Colors.white70),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Close"),
        )
      ],
    ),
  );
}

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B18),

      // ---------- APP BAR ----------
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,

        // ⭐ STUDIO-GRADE CINEMATIC TITLE
        title: TweenAnimationBuilder(
          tween: Tween(begin: 0.8, end: 1.0),
          duration: const Duration(seconds: 2),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) {
            return Transform.scale(
              scale: scale,
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Colors.blueAccent, Colors.purpleAccent],
                ).createShader(bounds),
                child: const Text(
                  "✨ AI Games World",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.6,
                    color: Colors.white,
                  ),
                ),
              ),
            );
          },
        ),

        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: () => showHelpGuide(context),
          ),
        ],
      ),

      // ---------- BODY ----------
      body: Stack(
        children: [
          // ⭐ STUDIO PARTICLE BACKGROUND
          const ParticleBackground(),

          Padding(
            padding: const EdgeInsets.all(20),
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              children: const [
                _GameCard("8 Puzzle", "🧩"),
                _GameCard("N Queens", "👑"),
                _GameCard("Demon & Monk", "🔥"),
                _GameCard("Water Jug", "💧"),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// ================= GAME CARD ==========================
// ======================================================

class _GameCard extends StatefulWidget {
  final String title;
  final String icon;
  const _GameCard(this.title, this.icon);

  @override
  State<_GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<_GameCard> {
  bool pressed = false;

  void open(BuildContext context) {
    Widget screen;

    if (widget.title == "8 Puzzle") {
      screen = const Puzzle8Screen(difficulty: "Medium");
    } else if (widget.title == "N Queens") {
      screen = const NQueensScreen();
    } else if (widget.title == "Water Jug") {
  screen = const WaterJugScreen();
    } else {
      screen = const DemonMonkScreen();
    }

    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => screen,
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position:
                  Tween(begin: const Offset(0.2, 0), end: Offset.zero)
                      .animate(anim),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => open(context),
      onTapDown: (_) => setState(() => pressed = true),
      onTapUp: (_) => setState(() => pressed = false),
      onTapCancel: () => setState(() => pressed = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 150),
        scale: pressed ? 0.94 : 1,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: const LinearGradient(
              colors: [Colors.blueAccent, Colors.purpleAccent],
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.blueAccent,
                blurRadius: 20,
                spreadRadius: -10,
              ),
            ],
          ),
          padding: const EdgeInsets.all(1.5),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                color: Colors.white.withOpacity(0.05),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(widget.icon,
                        style: const TextStyle(fontSize: 42)),
                    const SizedBox(height: 15),
                    Text(widget.title,
                        style: const TextStyle(
                            fontSize: 18, letterSpacing: 1.2)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
