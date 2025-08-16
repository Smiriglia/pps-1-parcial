import 'package:flutter/material.dart';
import 'dart:async';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeInController;
  late AnimationController _scanAnimationController;
  late AnimationController _backgroundAnimationController;
  late Animation<Alignment> _alignmentAnimation;

  @override
  void initState() {
    super.initState();

    // Controlador para la animación de desvanecimiento
    _fadeInController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    );

    // Controlador para la animación de escaneo
    _scanAnimationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    )..repeat();

    // Controlador para la animación del fondo
    _backgroundAnimationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 5),
    )..repeat(reverse: true);

    // Animación del gradiente
    _alignmentAnimation = Tween<Alignment>(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).animate(
      CurvedAnimation(
        parent: _backgroundAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    // Iniciar las animaciones
    _fadeInController.forward();

    // Navegar después de 5 segundos
    Timer(Duration(seconds: 5), () {
      Navigator.of(context).pushReplacementNamed('/login');
    });
  }

  @override
  void dispose() {
    _fadeInController.dispose();
    _scanAnimationController.dispose();
    _backgroundAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Fondo con gradiente animado
    return Scaffold(
      body: AnimatedBuilder(
        animation: _alignmentAnimation,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: _alignmentAnimation.value,
                end: Alignment.bottomLeft,
                colors: [
                  Colors.blue.shade800,
                  Colors.blue.shade400,
                ],
              ),
            ),
            child: child,
          );
        },
        child: FadeTransition(
          opacity: _fadeInController,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Texto "Fausto Smirigila"
                Text(
                  'Fausto Smirigila',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 16),
                // Texto "División 2"
                Text(
                  'División 2',
                  style: TextStyle(
                    fontSize: 24,
                    color: Colors.white70,
                  ),
                ),
                SizedBox(height: 32),
                // Stack para la imagen y la animación de escaneo
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Imagen principal (icon.png)
                    Image.asset(
                      'assets/icon.png',
                      width: 200,
                      height: 200,
                    ),
                    // Animación de línea de escaneo
                    AnimatedBuilder(
                      animation: _scanAnimationController,
                      builder: (context, child) {
                        return Positioned(
                          top: 200 * _scanAnimationController.value - 100,
                          child: Container(
                            width: 200,
                            height: 2,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
