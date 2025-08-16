import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<double> _logoAnimation;

  late AnimationController _nameController;
  late Animation<Offset> _nameAnimation;

  late AnimationController _divisionController;
  late Animation<Offset> _divisionAnimation;

  @override
  void initState() {
    super.initState();

    // Controlador y animación para el logotipo
    _logoController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _logoAnimation = CurvedAnimation(
      parent: _logoController,
      curve: Curves.elasticOut,
    );

    _logoController.forward();

    // Animación deslizante para el nombre
    _nameController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _nameAnimation = Tween<Offset>(
      begin: Offset(-1.5, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _nameController,
      curve: Curves.easeOut,
    ));

    _nameController.forward();

    // Animación deslizante para la división
    _divisionController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _divisionAnimation = Tween<Offset>(
      begin: Offset(1.5, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _divisionController,
      curve: Curves.easeOut,
    ));

    _divisionController.forward();

    // Timer para cambiar de pantalla
    Timer(Duration(seconds: 5), () {
      Navigator.of(context).pushReplacementNamed('/login');
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _nameController.dispose();
    _divisionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        // Ajustamos el overflow para que las burbujas puedan salir de los límites
        clipBehavior: Clip.none,
        children: [
          // Fondo gradiente animado
          AnimatedGradientBackground(),
          // Burbujas flotantes
          FloatingBubbles(),
          // Contenido centrado
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Animación del logotipo
                ScaleTransition(
                  scale: _logoAnimation,
                  child: Image.asset(
                    'assets/icon.png',
                    height: 260,
                  ),
                ),
                SizedBox(height: 24),
                // Animación deslizante del nombre
                SlideTransition(
                  position: _nameAnimation,
                  child: Text(
                    'Fausto Smiriglia',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: 16),
                // Animación deslizante de la división
                SlideTransition(
                  position: _divisionAnimation,
                  child: Text(
                    'División 2',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.normal,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Fondo gradiente animado
class AnimatedGradientBackground extends StatefulWidget {
  @override
  _AnimatedGradientBackgroundState createState() =>
      _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with TickerProviderStateMixin {
  late AnimationController _colorController;
  late Animation<Color?> _colorAnimation1;
  late Animation<Color?> _colorAnimation2;

  @override
  void initState() {
    super.initState();

    _colorController = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    );

    _colorAnimation1 = ColorTween(
      begin: Colors.blueAccent,
      end: Colors.purpleAccent,
    ).animate(_colorController);

    _colorAnimation2 = ColorTween(
      begin: Colors.redAccent,
      end: Colors.orangeAccent,
    ).animate(_colorController);

    _colorController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _colorController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_colorAnimation1.value!, _colorAnimation2.value!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        );
      },
    );
  }
}

// Burbujas flotantes
class FloatingBubbles extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: List.generate(20, (index) {
        final random = Random();
        final size = random.nextInt(60) + 20.0;
        final left = random.nextDouble() * MediaQuery.of(context).size.width;
        final delay = random.nextInt(5);

        return AnimatedBubble(
          size: size,
          left: left,
          delay: delay,
        );
      }),
    );
  }
}

class AnimatedBubble extends StatefulWidget {
  final double size;
  final double left;
  final int delay;

  const AnimatedBubble({
    Key? key,
    required this.size,
    required this.left,
    required this.delay,
  }) : super(key: key);

  @override
  _AnimatedBubbleState createState() => _AnimatedBubbleState();
}

class _AnimatedBubbleState extends State<AnimatedBubble>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late double bottomPosition;
  bool _animationInitialized = false;

  @override
  void initState() {
    super.initState();

    bottomPosition = -widget.size;

    _controller = AnimationController(
      duration: Duration(seconds: 10),
      vsync: this,
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Reiniciar la animación
        _controller.repeat();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_animationInitialized) {
      _animation = Tween<double>(
        begin: bottomPosition,
        end: MediaQuery.of(context).size.height + widget.size,
      ).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Curves.linear,
        ),
      );

      Future.delayed(Duration(seconds: widget.delay), () {
        if (mounted) _controller.forward();
      });

      _animationInitialized = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final random = Random();
    final colors = [
      Colors.white.withOpacity(0.3),
      Colors.white.withOpacity(0.5),
      Colors.white.withOpacity(0.7),
    ];

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Positioned(
          bottom: _animation.value,
          left: widget.left,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: colors[random.nextInt(colors.length)],
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}
