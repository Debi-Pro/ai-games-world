import 'package:flutter/material.dart';
import 'dart:math';

class GraffitiEffect extends StatefulWidget {
  const GraffitiEffect({super.key});

  @override
  State<GraffitiEffect> createState() => _GraffitiEffectState();
}

class _GraffitiEffectState extends State<GraffitiEffect>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_,__) {
        return CustomPaint(
          painter: _Painter(controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class _Painter extends CustomPainter {
  final double progress;
  _Painter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final rand = Random(2);
    final paint = Paint();

    for(int i=0;i<50;i++){
      paint.color = Colors.primaries[i%Colors.primaries.length]
          .withOpacity(1-progress);

      canvas.drawCircle(
        Offset(rand.nextDouble()*size.width,
            rand.nextDouble()*size.height),
        25*progress,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate)=>true;
}
