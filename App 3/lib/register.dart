import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  // Clave global para el formulario
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Variables para mostrar u ocultar las contraseñas
  bool _obscureTextPassword = true;
  bool _obscureTextConfirm = true;

  // Lista de opciones de registro rápido
  final List<Map<String, String>> quickRegisterOptions = [
    {'email': 'admin@admin.com', 'password': '111111'},
    {'email': 'invitado@invitado.com', 'password': '222222'},
    {'email': 'usuario@usuario.com', 'password': '333333'},
    {'email': 'anonimo@anonimo.com', 'password': '444444'},
    {'email': 'tester@tester.com', 'password': '555555'},
  ];

  String? selectedQuickRegister;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // Método para validar el correo electrónico
  String? _validateEmail(String value) {
    if (value.isEmpty) {
      return 'Por favor, ingresa tu correo electrónico';
    }
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value)) {
      return 'Ingresa un correo válido';
    }
    return null;
  }

  // Método para validar la contraseña
  String? _validatePassword(String value) {
    if (value.isEmpty) {
      return 'Por favor, ingresa una contraseña';
    } else if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }
    return null;
  }

  // Método para registrar al usuario
  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      if (passwordController.text != confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Las contraseñas no coinciden')),
        );
        return;
      }
      try {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/home');
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  // Método para alternar la visibilidad de la contraseña
  void _togglePasswordView() {
    setState(() {
      _obscureTextPassword = !_obscureTextPassword;
    });
  }

  // Método para alternar la visibilidad de la confirmación de contraseña
  void _toggleConfirmPasswordView() {
    setState(() {
      _obscureTextConfirm = !_obscureTextConfirm;
    });
  }

  // Método para llenar las credenciales de registro rápido
  void _fillCredentials(String email, String password) {
    setState(() {
      emailController.text = email;
      passwordController.text = password;
      confirmPasswordController.text = password;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Tema oscuro
    const primaryColor = Color(0xFF1E1E1E);
    const accentColor = Color(0xFFBB86FC);
    const backgroundColor = Color(0xFF121212);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            const SizedBox(height: 80),
            // Título de registro
            const Text(
              '¡Crea tu Cuenta',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 20),
            // Ícono de candado debajo de '¡Bienvenido!'
            const Icon(
              Icons.lock,
              size: 100,
              color: Colors.white70,
            ),
            const SizedBox(height: 30),
            const SizedBox(height: 50),
            // Formulario de registro
            Form(
              key: _formKey,
              child: Column(
                children: [
                  // Campo de correo electrónico
                  TextFormField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: 'Correo electrónico',
                      labelStyle: const TextStyle(color: Colors.white70),
                      prefixIcon:
                          const Icon(Icons.email, color: Colors.white70),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      filled: true,
                      fillColor: primaryColor,
                    ),
                    style: const TextStyle(color: Colors.white),
                    validator: (value) => _validateEmail(value ?? ''),
                  ),
                  const SizedBox(height: 20),
                  // Campo de contraseña
                  TextFormField(
                    controller: passwordController,
                    obscureText: _obscureTextPassword,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      labelStyle: const TextStyle(color: Colors.white70),
                      prefixIcon: const Icon(Icons.lock, color: Colors.white70),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureTextPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.white70,
                        ),
                        onPressed: _togglePasswordView,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      filled: true,
                      fillColor: primaryColor,
                    ),
                    style: const TextStyle(color: Colors.white),
                    validator: (value) => _validatePassword(value ?? ''),
                  ),
                  const SizedBox(height: 20),
                  // Campo de confirmación de contraseña
                  TextFormField(
                    controller: confirmPasswordController,
                    obscureText: _obscureTextConfirm,
                    decoration: InputDecoration(
                      labelText: 'Confirmar contraseña',
                      labelStyle: const TextStyle(color: Colors.white70),
                      prefixIcon:
                          const Icon(Icons.lock_outline, color: Colors.white70),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureTextConfirm
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.white70,
                        ),
                        onPressed: _toggleConfirmPasswordView,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      filled: true,
                      fillColor: primaryColor,
                    ),
                    style: const TextStyle(color: Colors.white),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, confirma tu contraseña';
                      } else if (value != passwordController.text) {
                        return 'Las contraseñas no coinciden';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  // Dropdown para registro rápido
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Registro rápido',
                      labelStyle: const TextStyle(color: Colors.white70),
                      prefixIcon:
                          const Icon(Icons.flash_on, color: Colors.white70),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      filled: true,
                      fillColor: primaryColor,
                    ),
                    dropdownColor: primaryColor,
                    style: const TextStyle(color: Colors.white),
                    items: quickRegisterOptions.map((option) {
                      return DropdownMenuItem<String>(
                        value: option['email'],
                        child: Text(
                          option['email']!,
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        final selectedOption = quickRegisterOptions.firstWhere(
                            (option) => option['email'] == newValue);
                        _fillCredentials(selectedOption['email']!,
                            selectedOption['password']!);
                      }
                    },
                  ),
                  const SizedBox(height: 30),
                  // Botón de registro
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _register,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Registrarse',
                        style: TextStyle(fontSize: 18, color: Colors.black),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Enlace para ir a la página de inicio de sesión
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('¿Ya tienes una cuenta?',
                          style: TextStyle(color: Colors.white70)),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/login');
                        },
                        child: const Text(
                          'Inicia sesión',
                          style: TextStyle(color: accentColor),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
