import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with TickerProviderStateMixin {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Declaración de las variables de animación
  late AnimationController _backgroundAnimationController;
  late Animation<Color?> _colorAnimation1;
  late Animation<Color?> _colorAnimation2;

  late AnimationController _buttonAnimationController;
  late Animation<Offset> _formAnimation;
  late Animation<double> _titleAnimation;

  final List<Map<String, String>> quickRegisterOptions = [
    {'email': 'admin@admin.com', 'password': '111111'},
    {'email': 'invitado@invitado.com', 'password': '222222'},
    {'email': 'usuario@usuario.com', 'password': '333333'},
    {'email': 'anonimo@anonimo.com', 'password': '444444'},
    {'email': 'tester@tester.com', 'password': '555555'},
  ];

  @override
  void initState() {
    super.initState();
    // Inicialización del AnimationController para el fondo
    _backgroundAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);

    // Inicialización de las animaciones de color con temática infantil y de rompecabezas
    _colorAnimation1 = ColorTween(
      begin: Colors.lightBlueAccent,
      end: Colors.pinkAccent,
    ).animate(_backgroundAnimationController);

    _colorAnimation2 = ColorTween(
      begin: Colors.pinkAccent,
      end: Colors.yellowAccent,
    ).animate(_backgroundAnimationController);

    // Animación para los elementos
    _buttonAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _formAnimation = Tween<Offset>(
      begin: const Offset(0.0, 1.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _buttonAnimationController,
        curve: Curves.easeOut,
      ),
    );

    _titleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _buttonAnimationController,
        curve: Curves.easeOut,
      ),
    );

    // Iniciar la animación
    _buttonAnimationController.forward();
  }

  @override
  void dispose() {
    // Liberación de recursos
    _backgroundAnimationController.dispose();
    _buttonAnimationController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String value) {
    final emailPattern = r'^[^@]+@[^@]+\.[^@]+';
    final regExp = RegExp(emailPattern);

    if (value.isEmpty) {
      return 'El campo de correo es obligatorio';
    } else if (!regExp.hasMatch(value)) {
      return 'Ingresa un correo válido';
    }
    return null;
  }

  String? _validatePassword(String value) {
    if (value.isEmpty) {
      return 'La contraseña es obligatoria';
    } else if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }
    return null;
  }

  void _quickRegister(String email, String password) {
    setState(() {
      emailController.text = email;
      passwordController.text = password;
      confirmPasswordController.text = password;
    });
  }

  void _register() async {
    if (_formKey.currentState!.validate()) {
      try {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/login');
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al crear la cuenta: ${e.toString()}'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Definición del esquema de color
    const Color accentColor = Colors.white;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _backgroundAnimationController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _colorAnimation1.value ?? Colors.lightBlueAccent,
                  _colorAnimation2.value ?? Colors.pinkAccent,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: child,
          );
        },
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FadeTransition(
                  opacity: _titleAnimation,
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      const Text(
                        '¡Regístrate y juega!',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: accentColor,
                          fontFamily: 'Comic Sans MS',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                SlideTransition(
                  position: _formAnimation,
                  child: Card(
                    color: Colors.white.withOpacity(0.9),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextFormField(
                              controller: emailController,
                              decoration: const InputDecoration(
                                labelText: 'Correo',
                                labelStyle: TextStyle(
                                  color: Colors.deepOrange,
                                  fontFamily: 'Comic Sans MS',
                                ),
                              ),
                              style: const TextStyle(
                                color: Colors.deepOrange,
                                fontFamily: 'Comic Sans MS',
                              ),
                              validator: (value) => _validateEmail(value ?? ''),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: passwordController,
                              decoration: const InputDecoration(
                                labelText: 'Contraseña',
                                labelStyle: TextStyle(
                                  color: Colors.deepOrange,
                                  fontFamily: 'Comic Sans MS',
                                ),
                              ),
                              style: const TextStyle(
                                color: Colors.deepOrange,
                                fontFamily: 'Comic Sans MS',
                              ),
                              obscureText: true,
                              validator: (value) =>
                                  _validatePassword(value ?? ''),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: confirmPasswordController,
                              decoration: const InputDecoration(
                                labelText: 'Confirma Contraseña',
                                labelStyle: TextStyle(
                                  color: Colors.deepOrange,
                                  fontFamily: 'Comic Sans MS',
                                ),
                              ),
                              style: const TextStyle(
                                color: Colors.deepOrange,
                                fontFamily: 'Comic Sans MS',
                              ),
                              obscureText: true,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Confirma la contraseña';
                                } else if (value != passwordController.text) {
                                  return 'Las contraseñas no coinciden';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _register,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.lightBlueAccent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 40.0, vertical: 12.0),
                                child: Text(
                                  'Registrarse',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontFamily: 'Comic Sans MS',
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  '¿Ya tienes una cuenta? ',
                                  style: TextStyle(
                                    color: Colors.deepOrange,
                                    fontFamily: 'Comic Sans MS',
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pushNamed(context, '/login');
                                  },
                                  child: const Text(
                                    'Inicia sesión',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.deepOrange,
                                      fontFamily: 'Comic Sans MS',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            // Mostrar opciones de registro rápido como botones
                            Wrap(
                              spacing: 8.0,
                              runSpacing: 8.0,
                              alignment: WrapAlignment.center,
                              children: quickRegisterOptions.map((option) {
                                return ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.yellowAccent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  onPressed: () {
                                    _quickRegister(
                                        option['email']!, option['password']!);
                                  },
                                  child: Text(
                                    option['email']!.split('@')[0],
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontFamily: 'Comic Sans MS',
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
