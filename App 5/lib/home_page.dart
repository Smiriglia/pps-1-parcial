// home.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qrscan/qrscan.dart' as scanner;
import 'package:permission_handler/permission_handler.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  int totalCredits = 0;
  Map<String, int> scannedCodes = {};
  bool _hasCameraPermission = false;

  late AnimationController _scanAnimationController;

  @override
  void initState() {
    super.initState();
    _checkCameraPermission();
    _loadUserData();

    // Animación de línea de escaneo
    _scanAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: false);
  }

  @override
  void dispose() {
    _scanAnimationController.dispose();
    super.dispose();
  }

  void _checkCameraPermission() async {
    var status = await Permission.camera.status;
    if (status.isGranted) {
      setState(() {
        _hasCameraPermission = true;
      });
    } else {
      status = await Permission.camera.request();
      setState(() {
        _hasCameraPermission = status.isGranted;
      });
      if (!status.isGranted) {
        _showMessage('Permiso de cámara denegado');
      }
    }
  }

  void _loadUserData() async {
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      _showMessage('Usuario no autenticado');
      return;
    }

    DocumentReference docRef =
        FirebaseFirestore.instance.collection('users').doc(currentUser.uid);
    DocumentSnapshot data = await docRef.get();
    if (data.exists) {
      setState(() {
        totalCredits = data['credits'] ?? 0;
        scannedCodes = Map<String, int>.from(data['scannedCodes'] ?? {});
      });
    } else {
      await docRef.set({
        'credits': 0,
        'scannedCodes': {},
      });
      setState(() {
        totalCredits = 0;
        scannedCodes = {};
      });
    }
  }

  void _processQRCode(String code) async {
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      _showMessage('Usuario no autenticado');
      return;
    }

    String email = currentUser.email ?? '';
    bool isAdmin = email == 'admin@admin.com';

    DocumentReference docRef =
        FirebaseFirestore.instance.collection('users').doc(currentUser.uid);
    DocumentSnapshot data = await docRef.get();

    if (!data.exists) {
      await docRef.set({'credits': 0, 'scannedCodes': {}});
      data = await docRef.get();
    }

    Map<String, dynamic> scannedCodesMap =
        Map<String, dynamic>.from(data['scannedCodes'] ?? {});
    int scanCount = scannedCodesMap[code]?.toInt() ?? 0;

    if (!isAdmin && scanCount >= 1) {
      _showMessageDialog('Este código ya ha sido escaneado.');
    } else if (isAdmin && scanCount >= 2) {
      _showMessageDialog(
          'Los administradores solo pueden escanear el mismo código dos veces.');
    } else {
      _addCredit(code, docRef, scanCount);
    }
  }

  void _addCredit(
      String code, DocumentReference docRef, int currentScanCount) async {
    int creditToAdd = 0;
    String creditMessage = '';
    IconData dialogIcon = Icons.info_outline;

    switch (code) {
      case '8c95def646b6127282ed50454b73240300dccabc':
        creditToAdd = 10;
        creditMessage = '¡Has ganado 10 créditos!';
        dialogIcon = Icons.star;
        break;
      case 'ae338e4e0cbb4e4bcffaf9ce5b409feb8edd5172':
        creditToAdd = 50;
        creditMessage = '¡Has ganado 50 créditos!';
        dialogIcon = Icons.stars;
        break;
      case '2786f4877b9091dcad7f35751bfcf5d5ea712b2f':
        creditToAdd = 100;
        creditMessage = '¡Has ganado 100 créditos!';
        dialogIcon = Icons.emoji_events;
        break;
      default:
        _showMessageDialog('Código QR inválido, intenta nuevamente.', Icons.error);
        return;
    }

    int newScanCount = currentScanCount + 1;

    try {
      await docRef.update({
        'credits': FieldValue.increment(creditToAdd),
        'scannedCodes.$code': newScanCount,
      });
    } catch (error) {
      if (error is FirebaseException && error.code == 'not-found') {
        await docRef.set({
          'credits': creditToAdd,
          'scannedCodes': {code: newScanCount},
        });
      } else {
        _showMessageDialog('Error al actualizar datos: $error', Icons.error);
        return;
      }
    }

    setState(() {
      totalCredits += creditToAdd;
      scannedCodes[code] = newScanCount;
    });

    _showMessageDialog(creditMessage, dialogIcon);
  }

  void _showMessageDialog(String message, [IconData? iconData]) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.blueAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          contentPadding: const EdgeInsets.all(20),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                iconData ?? Icons.info_outline,
                size: 60,
                color: Colors.white,
              ),
              const SizedBox(height: 20),
              Text(
                message,
                style: const TextStyle(
                  fontSize: 22,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              child: const Text(
                'Aceptar',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
              style: TextButton.styleFrom(
                backgroundColor: Colors.blueGrey,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _clearCredits() async {
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      _showMessage('Usuario no autenticado');
      return;
    }

    DocumentReference docRef =
        FirebaseFirestore.instance.collection('users').doc(currentUser.uid);
    await docRef
        .set({'credits': 0, 'scannedCodes': {}}, SetOptions(merge: true));
    setState(() {
      totalCredits = 0;
      scannedCodes = {};
    });
    _showMessage('Créditos limpiados');
  }

  void _scanQRCode() async {
    try {
      String? code = await scanner.scan();
      if (code != null) {
        debugPrint('Código QR detectado: $code');
        _processQRCode(code);
      } else {
        debugPrint('No se detectó código QR.');
      }
    } catch (e) {
      _showMessageDialog('Error al escanear el código QR: $e', Icons.error);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasCameraPermission) {
      return Scaffold(
        appBar: _buildAppBar(),
        body: const Center(child: Text('Permiso de cámara denegado')),
      );
    }

    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.blueGrey,
      elevation: 0,
      title: const Text(
        'Carga de Crédito',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.delete_forever, color: Colors.white),
        onPressed: () {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                backgroundColor: Colors.white,
                title: const Text(
                  'Confirmar',
                  style: TextStyle(color: Colors.blueGrey),
                ),
                content: const Text(
                  '¿Está seguro de que desea limpiar los créditos?',
                  style: TextStyle(color: Colors.black87),
                ),
                actions: <Widget>[
                  TextButton(
                    child: const Text('Cancelar',
                        style: TextStyle(color: Colors.blueGrey)),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  TextButton(
                    child: const Text('Aceptar',
                        style: TextStyle(color: Colors.blueGrey)),
                    onPressed: () {
                      Navigator.of(context).pop();
                      _clearCredits();
                    },
                  ),
                ],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              );
            },
          );
        },
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.exit_to_app, color: Colors.white),
          onPressed: () {
            FirebaseAuth.instance.signOut();
            Navigator.pushReplacementNamed(context, '/login');
          },
        ),
      ],
    );
  }

  Widget _buildBody() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF1A1A1A),
            Color(0xFF333333),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          // Línea de escaneo
          AnimatedBuilder(
            animation: _scanAnimationController,
            builder: (context, child) {
              return Positioned(
                top: MediaQuery.of(context).size.height *
                    _scanAnimationController.value,
                left: 0,
                right: 0,
                child: Container(
                  height: 2,
                  color: Colors.blueAccent.withOpacity(0.5),
                ),
              );
            },
          ),
          // Contenido
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  flex: 5,
                  child: Center(
                    child: SingleChildScrollView(
                      child: Card(
                        elevation: 8,
                        margin: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        color: Colors.white.withOpacity(0.9),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          width: double.infinity,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'CRÉDITOS',
                                style: TextStyle(
                                  fontSize: 36,
                                  color: Colors.blueGrey[800],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 20),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 500),
                                transitionBuilder: (Widget child,
                                    Animation<double> animation) {
                                  return ScaleTransition(
                                    child: child,
                                    scale: animation,
                                  );
                                },
                                child: Text(
                                  '$totalCredits',
                                  key: ValueKey<int>(totalCredits),
                                  style: TextStyle(
                                    fontSize: 60,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blueGrey[800],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32.0, vertical: 16.0),
                          textStyle: const TextStyle(fontSize: 22),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30.0),
                          ),
                          elevation: 5,
                          shadowColor: Colors.black.withOpacity(0.5),
                        ),
                        onPressed: _scanQRCode,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.qr_code_scanner, size: 28),
                            SizedBox(width: 10),
                            Text(
                              'Escanear Código QR',
                              style: TextStyle(fontWeight: FontWeight.bold),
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
        ],
      ),
    );
  }
}
