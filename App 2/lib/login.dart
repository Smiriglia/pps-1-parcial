import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math'; // Importado para generar posiciones aleatorias

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String? selectedQuickLogin;

  final List<Map<String, String>> quickLoginOptions = [
    {'email': 'admin@admin.com', 'password': '111111'},
    {'email': 'invitado@invitado.com', 'password': '222222'},
    {'email': 'usuario@usuario.com', 'password': '333333'},
    {'email': 'anonimo@anonimo.com', 'password': '444444'},
    {'email': 'tester@tester.com', 'password': '555555'},
  ];

  void _fillCredentials(String email, String password) {
    setState(() {
      emailController.text = email;
      passwordController.text = password;
    });
  }

  // Generar una lista de burbujas animadas
  List<Widget> _buildAnimatedBubbles() {
    List<Widget> bubbles = [];
    Random random = Random();
    List<String> flagImages = [
      'assets/es_flag.png',
      'assets/gb_flag.png',
      'assets/pt_flag.png',
    ];

    for (int i = 0; i < 15; i++) {
      // Generar posiciones y tamaños aleatorios
      double size = 30 + random.nextDouble() * 40; // Tamaño entre 30 y 70
      double startX = random.nextDouble() * MediaQuery.of(context).size.width;
      double startY = random.nextDouble() * MediaQuery.of(context).size.height;
      double endX = random.nextDouble() * MediaQuery.of(context).size.width;
      double endY = random.nextDouble() * MediaQuery.of(context).size.height;
      int duration =
          8000 + random.nextInt(4000); // Duración entre 8 y 12 segundos

      bubbles.add(AnimatedBubble(
        imagePath: flagImages[random.nextInt(flagImages.length)],
        size: size,
        startPosition: Offset(startX, startY),
        endPosition: Offset(endX, endY),
        duration: duration,
      ));
    }
    return bubbles;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Utiliza un Stack para superponer las burbujas y el contenido
      body: Stack(
        children: [
          // Imagen de fondo con temática infantil
          Container(
            decoration: BoxDecoration(
              color: Colors.lightBlueAccent, // Color de fondo
            ),
          ),
          // Burbujas animadas
          ..._buildAnimatedBubbles(),
          // Contenido principal
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24.0),
              child: Card(
                color: Colors.blueAccent.withOpacity(1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 8,
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Iniciar Sesión',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'ComicSans',
                        ),
                      ),
                      SizedBox(height: 20),
                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(
                          labelText: 'Correo Electrónico',
                          prefixIcon: Icon(Icons.email, color: Colors.white),
                          labelStyle: TextStyle(color: Colors.white),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.yellow),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.lightBlueAccent.withOpacity(0.5),
                        ),
                        style: TextStyle(color: Colors.white),
                      ),
                      SizedBox(height: 20),
                      TextField(
                        controller: passwordController,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: Icon(Icons.lock, color: Colors.white),
                          labelStyle: TextStyle(color: Colors.white),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.yellow),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.lightBlueAccent.withOpacity(0.5),
                        ),
                        obscureText: true,
                        style: TextStyle(color: Colors.white),
                      ),
                      SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () async {
                          try {
                            await FirebaseAuth.instance
                                .signInWithEmailAndPassword(
                              email: emailController.text.trim(),
                              password: passwordController.text.trim(),
                            );
                            if (!mounted) return;
                            Navigator.pushReplacementNamed(context, '/home');
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      'Error al iniciar sesión: ${e.toString()}')),
                            );
                          }
                        },
                        child: Text('Ingresar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.yellowAccent,
                          foregroundColor: Colors.black,
                          textStyle: TextStyle(
                            fontSize: 18,
                            fontFamily: 'ComicSans',
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(
                              horizontal: 40, vertical: 12),
                        ),
                      ),
                      SizedBox(height: 20),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/register');
                        },
                        child: Text(
                          '¿No tienes una cuenta? Regístrate',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'ComicSans',
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      DropdownButton<String>(
                        value: selectedQuickLogin,
                        hint: Text('Inicio rápido',
                            style: TextStyle(color: Colors.white)),
                        dropdownColor: Colors.lightBlue,
                        iconEnabledColor: Colors.white,
                        isExpanded: true,
                        items: quickLoginOptions.map((option) {
                          return DropdownMenuItem<String>(
                            value: option['email'],
                            child: Text(option['email']!,
                                style: TextStyle(color: Colors.white)),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            selectedQuickLogin = newValue;
                            if (newValue != null) {
                              final selectedOption =
                                  quickLoginOptions.firstWhere(
                                (option) => option['email'] == newValue,
                              );
                              _fillCredentials(selectedOption['email']!,
                                  selectedOption['password']!);
                            }
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Widget personalizado para las burbujas animadas
class AnimatedBubble extends StatefulWidget {
  final String imagePath;
  final double size;
  final Offset startPosition;
  final Offset endPosition;
  final int duration;

  const AnimatedBubble({
    Key? key,
    required this.imagePath,
    required this.size,
    required this.startPosition,
    required this.endPosition,
    required this.duration,
  }) : super(key: key);

  @override
  _AnimatedBubbleState createState() => _AnimatedBubbleState();
}

class _AnimatedBubbleState extends State<AnimatedBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;
  late double opacity;

  @override
  void initState() {
    super.initState();
    opacity = 0.5 + Random().nextDouble() * 0.5; // Opacidad entre 0.5 y 1.0

    _controller = AnimationController(
      duration: Duration(milliseconds: widget.duration),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<Offset>(
      begin: widget.startPosition,
      end: widget.endPosition,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          left: _animation.value.dx - widget.size / 2,
          top: _animation.value.dy - widget.size / 2,
          child: Opacity(
            opacity: opacity,
            child: CircleAvatar(
              radius: widget.size / 2,
              backgroundColor: Colors.transparent,
              child: Image.asset(
                widget.imagePath,
                width: widget.size,
                height: widget.size,
              ),
            ),
          ),
        );
      },
    );
  }
}
