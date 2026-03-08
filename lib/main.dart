import 'package:flutter/material.dart';
import 'splash_screen.dart';

void main() {
  runApp(const AIGamesWorld());
}

class AIGamesWorld extends StatelessWidget {
  const AIGamesWorld({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

