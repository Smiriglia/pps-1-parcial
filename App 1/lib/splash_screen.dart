import 'dart:math';

import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_animate/flutter_animate.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 4),
    )..repeat();

    Timer(Duration(seconds: 5), () {
      Navigator.of(context).pushReplacementNamed('/login');
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Animated background
          AnimatedBuilder(
            animation: _controller,
            builder: (_, __) => CustomPaint(
              painter: BackgroundPainter(_controller.value),
            ),
          ),
          // Content
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Image.asset(
                  'lib/assets/icon.png',
                  height: 250,
                )
                .animate()
                .fadeIn(duration: 600.ms, curve: Curves.easeOutQuad)
                .scale(delay: 200.ms, duration: 600.ms),
                SizedBox(height: 24),
                // App name
                Text(
                  'División 2',
                  style: TextStyle(fontSize: 45, fontWeight: FontWeight.bold, color: Colors.white),
                )
                .animate()
                .fadeIn(delay: 300.ms, duration: 500.ms)
                .slideY(begin: 0.2, end: 0),
                SizedBox(height: 8),
                // Tagline
                Text(
                  'Fausto Smiriglia',
                  style: TextStyle(fontSize: 25, color: Colors.white70),
                )
                .animate()
                .fadeIn(delay: 500.ms, duration: 500.ms),
                SizedBox(height: 48),
                // Loading indicator
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                )
                .animate()
                .fadeIn(delay: 800.ms, duration: 500.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BackgroundPainter extends CustomPainter {
  final double animationValue;

  BackgroundPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          Color(0xFF6A1B9A),
          Color(0xFF4A148C),
          Colors.black,
        ],
        stops: [0.0, 0.5, 1.0],
        center: Alignment(
          sin(animationValue * 2 * 3.14) * 0.5,
          cos(animationValue * 2 * 3.14) * 0.5,
        ),
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    // Add some animated particles
    final particlePaint = Paint()..color = Colors.white.withOpacity(0.6);
    for (var i = 0; i < 50; i++) {
      final x = (size.width * i / 50 + animationValue * size.width / 2) % size.width;
      final y = size.height / 2 + sin((x / size.width + animationValue) * 4 * 3.14) * size.height / 4;
      canvas.drawCircle(Offset(x, y), 2, particlePaint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}