import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _alarmController;
  late Animation<Color?> _backgroundColorAnimation;
  late Animation<double> _iconScaleAnimation;

  @override
  void initState() {
    super.initState();

    // Controlador para la animación de alarma
    _alarmController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 1),
    )..repeat(reverse: true);

    // Animación para el cambio de color de fondo simulando una alarma
    _backgroundColorAnimation = ColorTween(
      begin: Color(0xFF1E1E1E), // Gris oscuro
      end: Color(0xFF8B0000), // Rojo oscuro
    ).animate(_alarmController);

    // Animación para el escalado del ícono
    _iconScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _alarmController,
      curve: Curves.easeInOut,
    ));

    // Navegar a la pantalla de login después de 5 segundos
    Timer(Duration(seconds: 5), () {
      Navigator.of(context).pushReplacementNamed('/login');
    });
  }

  @override
  void dispose() {
    _alarmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _alarmController,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: _backgroundColorAnimation.value,
          body: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    // Título de la aplicación
                    Image.asset(
                      'assets/icon.png',
                      height: 200, // Tamaño aumentado
                    ),
                    Text(
                      'App de Seguridad',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFCCCCCC), // Gris claro
                      ),
                    ),
                    SizedBox(height: 30),
                    // Información del alumno
                    Text(
                      'Fausto Smiriglia',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFCCCCCC),
                      ),
                    ),
                    SizedBox(height: 15),
                    Text(
                      'División 2',
                      style: TextStyle(
                        fontSize: 20,
                        color: Color(0xFF999999), // Gris intermedio
                      ),
                    ),
                    SizedBox(height: 30),
                    // Animación del ícono de seguridad
                    ScaleTransition(
                      scale: _iconScaleAnimation,
                      child: Icon(
                        Icons.lock,
                        size: 100,
                        color: Color(0xFFCCCCCC),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
