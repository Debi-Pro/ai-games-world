import 'package:flutter/material.dart';

class AIFeedback {

  static void show(BuildContext context, String msg) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF101623),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 900),
        content: Text(
          msg,
          style: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }
}
