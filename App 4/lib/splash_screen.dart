import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _textAnimationController;
  late Animation<double> _textAnimation;

  late AnimationController _puzzleAnimationController;
  late List<PuzzlePiece> _puzzlePieces;

  @override
  void initState() {
    super.initState();

    // Navegar al login después de 3 segundos
    Timer(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacementNamed('/login');
    });

    // Animación para el texto que rebota
    _textAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    )..repeat(reverse: true);

    _textAnimation = Tween<double>(begin: 0, end: -30).animate(
      CurvedAnimation(
        parent: _textAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    // Animación para las piezas de rompecabezas
    _puzzleAnimationController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat();

    _puzzlePieces = List.generate(15, (index) => PuzzlePiece());

    _puzzleAnimationController.addListener(() {
      setState(() {
        for (var piece in _puzzlePieces) {
          piece.update();
        }
      });
    });
  }

  @override
  void dispose() {
    _textAnimationController.dispose();
    _puzzleAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Estética con temática de rompecabezas
    return Scaffold(
      body: Stack(
        children: [
          // Fondo con gradiente suave
          AnimatedBackground(controller: _puzzleAnimationController),
          // Piezas de rompecabezas
          CustomPaint(
            painter: PuzzlePainter(_puzzlePieces),
            child: Container(),
          ),
          // Contenido principal
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AnimatedBuilder(
                  animation: _textAnimationController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _textAnimation.value),
                      child: child,
                    );
                  },
                  child: const Text(
                    'Fausto Smiriglia',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                Image.asset(
                  'assets/icon.png',
                  height: 200, // Tamaño aumentado
                ),
                const SizedBox(height: 16),
                // Imagen (puede ser una pieza de rompecabezas)
                Icon(
                  Icons.extension, // Icono de pieza de rompecabezas
                  size: 100,
                  color: Colors.white,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Division 2',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.normal,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Fondo animado con colores suaves
class AnimatedBackground extends StatelessWidget {
  final AnimationController controller;

  const AnimatedBackground({required this.controller, super.key});

  @override
  Widget build(BuildContext context) {
    final Animation<Color?> colorAnimation1 = ColorTween(
      begin: Color.fromARGB(255, 255, 60, 229),
      end: Color.fromARGB(255, 238, 170, 255),
    ).animate(controller);

    final Animation<Color?> colorAnimation2 = ColorTween(
      begin: Color.fromARGB(255, 255, 60, 229),
      end: Color.fromARGB(255, 238, 170, 255),
    ).animate(controller);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                colorAnimation1.value ?? Colors.blueAccent,
                colorAnimation2.value ?? Colors.lightBlueAccent,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        );
      },
    );
  }
}

// Clase para las piezas de rompecabezas
class PuzzlePiece {
  late double x;
  late double y;
  late double size;
  late double speed;
  late Color color;
  late double rotation;

  PuzzlePiece() {
    reset();
  }

  void reset() {
    final random = Random();
    x = random.nextDouble(); // Posición horizontal aleatoria
    y = random.nextDouble() * -1.0; // Comienza encima de la pantalla
    size = random.nextDouble() * 40 + 20; // Tamaño aleatorio
    speed = random.nextDouble() * 0.002 + 0.001; // Velocidad aleatoria
    rotation = random.nextDouble() * 360; // Rotación aleatoria
    color = Colors.white.withOpacity(random.nextDouble() * 0.5 + 0.5);
  }

  void update() {
    y += speed;
    rotation += speed * 100;
    if (y - size > 1.0) {
      reset();
    }
  }
}

class PuzzlePainter extends CustomPainter {
  final List<PuzzlePiece> puzzlePieces;

  PuzzlePainter(this.puzzlePieces);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    for (var piece in puzzlePieces) {
      paint.color = piece.color;
      canvas.save();
      canvas.translate(piece.x * size.width, piece.y * size.height);
      canvas.rotate(piece.rotation);
      _drawPuzzlePiece(canvas, paint, piece.size);
      canvas.restore();
    }
  }

  void _drawPuzzlePiece(Canvas canvas, Paint paint, double size) {
    Path path = Path();
    double s = size / 2;

    path.moveTo(-s, -s / 2);
    path.lineTo(-s, s / 2);
    path.quadraticBezierTo(-s, s, -s / 2, s);
    path.lineTo(s / 2, s);
    path.quadraticBezierTo(s, s, s, s / 2);
    path.lineTo(s, -s / 2);
    path.quadraticBezierTo(s, -s, s / 2, -s);
    path.lineTo(-s / 2, -s);
    path.quadraticBezierTo(-s, -s, -s, -s / 2);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
