import 'package:flutter/material.dart';

class GameScreen extends StatelessWidget {
  final String title;

  const GameScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),

      // ⭐ AppBar already has a back arrow automatically
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(title),
        centerTitle: true,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "$title coming soon...",
              style: const TextStyle(fontSize: 24),
            ),

            const SizedBox(height: 30),

            // 🔥 Return Button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                backgroundColor: Colors.blueAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () {
                Navigator.pop(context); // 👈 Go back to HomeScreen
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text(
                "Return to Games",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

