import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';
import 'package:torch_light/torch_light.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:assets_audio_player/assets_audio_player.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _alarmaActiva = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final AssetsAudioPlayer _player = AssetsAudioPlayer();

  // Mapa de sonidos personalizados
  final Map<String, String> _sonidos = {
    'izquierda': 'sonido_izquierda.mp3',
    'derecha': 'sonido_derecha.mp3',
    'vertical': 'sonido_vertical.mp3',
    'horizontal': 'sonido_horizontal.mp3',
    'error': 'sonido_error.mp3',
  };

  // Variable para asegurar que solo haya un listener
  bool _isListening = false;

  // Variable para controlar el tiempo entre eventos (debounce)
  DateTime? _lastEventTime;

  @override
  void initState() {
    super.initState();
    _detectarMovimiento();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  // Reproducir un sonido
  Future<void> _reproducirSonido(String clave) async {
    try {
      String? audioFile = _sonidos[clave];
      if (audioFile == null) return;

      if (_player.isPlaying.value) {
        await _player.stop();
      }

      await _player.open(
        Audio('assets/audio/$audioFile'),
        autoStart: true,
        showNotification: false,
      );
    } catch (e) {
      debugPrint('Error al reproducir el sonido: $e');
    }
  }

  // Activar la linterna
  Future<void> _activarLuz() async {
    try {
      await TorchLight.enableTorch();
      await Future.delayed(const Duration(seconds: 5));
      await TorchLight.disableTorch();
    } catch (e) {
      debugPrint('Error al activar la linterna: $e');
    }
  }

  // Vibrar el dispositivo
  Future<void> _vibrar() async {
    try {
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 5000);
      }
    } catch (e) {
      debugPrint('Error al vibrar el dispositivo: $e');
    }
  }

  // Detección de movimiento del dispositivo
  void _detectarMovimiento() {
    if (!_isListening) {
      _isListening = true;
      userAccelerometerEvents.listen((UserAccelerometerEvent event) {
        if (_alarmaActiva) {
          // Debounce para evitar múltiples activaciones
          final now = DateTime.now();
          if (_lastEventTime == null ||
              now.difference(_lastEventTime!) > const Duration(seconds: 1)) {
            _lastEventTime = now;

            if (event.x > 2) {
              _reproducirSonido('izquierda');
            } else if (event.x < -2) {
              _reproducirSonido('derecha');
            } else if (event.z > 2) {
              _activarLuz();
              _reproducirSonido('vertical');
            } else if (event.z < -2) {
              _vibrar();
              _reproducirSonido('horizontal');
            }
          }
        }
      });
    }
  }

  // Función para desactivar la alarma con contraseña
  Future<void> _desactivarAlarma(BuildContext context) async {
    String? password = await _mostrarDialogoContrasena(context);
    User? user = _auth.currentUser;

    if (user != null && password != null) {
      try {
        await _auth.signInWithEmailAndPassword(
            email: user.email!, password: password);
        if (!mounted) return; // Verificación de mounted
        setState(() {
          _alarmaActiva = false;
        });
      } catch (e) {
        // Si la contraseña es incorrecta, activar luz, vibración y sonido por 5 segundos
        await Future.wait([
          _reproducirSonido('error'),
          _activarLuz(),
          _vibrar(),
        ]);
        if (!mounted) return; // Verificación de mounted
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contraseña incorrecta'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    } else {
      debugPrint("No hay usuario autenticado o contraseña no ingresada.");
    }
  }

  // Diálogo para solicitar la contraseña
  Future<String?> _mostrarDialogoContrasena(BuildContext context) async {
    String password = '';
    return await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ingresar contraseña'),
          content: TextField(
            obscureText: true,
            onChanged: (value) {
              password = value;
            },
            onSubmitted: (value) {
              Navigator.of(context).pop(password);
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(password);
              },
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );
  }

  // Función para manejar la activación/desactivación de la alarma
  void _toggleAlarma() {
    if (_alarmaActiva) {
      _desactivarAlarma(context);
    } else {
      setState(() {
        _alarmaActiva = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Definición del esquema de color serio
    const Color primaryColor = Color.fromARGB(255, 0, 95, 43); // Verde oscuro
    const Color accentColor = Color(0xFFCC0000); // Rojo oscuro
    const Color backgroundColor =
        Color.fromARGB(255, 0, 95, 43); // Verde oscuro

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          "Alarma",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: Colors.white),
            onPressed: () {
              FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
          )
        ],
      ),
      body: GestureDetector(
        onTap: _toggleAlarma,
        child: Container(
          color: _alarmaActiva ? accentColor : backgroundColor,
          width: double.infinity,
          height: double.infinity,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _alarmaActiva ? Icons.lock : Icons.lock_open,
                  size: 100,
                  color: Colors.white,
                ),
                const SizedBox(height: 20),
                Text(
                  _alarmaActiva ? 'Alarma Activada' : 'Activar Alarma',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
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
