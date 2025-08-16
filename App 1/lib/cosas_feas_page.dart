import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'package:flutter_animate/flutter_animate.dart';

class CosasFeasPage extends StatefulWidget {
  const CosasFeasPage({Key? key}) : super(key: key);

  @override
  _CosasFeasPageState createState() => _CosasFeasPageState();
}

class _CosasFeasPageState extends State<CosasFeasPage> {
  List<Map<String, String>> userPhotos = [];
  bool isLoading = true; // Variable para controlar el estado de carga

  @override
  void initState() {
    super.initState();
    _loadUserPhotos();
  }

  Future<void> uploadPhotos(BuildContext context, {required bool fromCamera}) async {
    setState(() {
      isLoading = true; // Comienza la carga
    });

    final picker = ImagePicker();
    List<XFile>? pickedFiles;

    if (fromCamera) {
      final pickedFile = await picker.pickImage(source: ImageSource.camera);
      if (pickedFile != null) {
        pickedFiles = [pickedFile];
      }
    } else {
      pickedFiles = await picker.pickMultiImage();
    }

    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      String userId = FirebaseAuth.instance.currentUser!.uid;
      String email = FirebaseAuth.instance.currentUser!.email ?? "unknown@example.com";
      String username = email.split('@').first;

      for (var pickedFile in pickedFiles) {
        File file = File(pickedFile.path);
        String fileName = '${username}_${DateTime.now().toIso8601String()}';

        final storageRef = FirebaseStorage.instance.ref().child('cosas_feas/$fileName');
        await storageRef.putFile(file);

        await FirebaseFirestore.instance.collection('fotos_feas').add({
          'url': await storageRef.getDownloadURL(),
          'user': username,
          'date': DateTime.now().toLocal().toString().split(' ')[0].replaceAll('-', '/') + ' ' + DateTime.now().toLocal().toString().split(' ')[1].substring(0, 5),
          'userId': userId,
          'votos': 0
        });
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fotos subidas')),
      );
      await _loadUserPhotos(); // Espera a que se carguen las fotos actualizadas
    }

    setState(() {
      isLoading = false; // Finaliza la carga
    });
  }

  Future<void> _loadUserPhotos() async {
    setState(() {
      isLoading = true; // Comienza la carga
    });

    String email = FirebaseAuth.instance.currentUser!.email!;
    String username = email.split('@').first;

    ListResult feasResult = await FirebaseStorage.instance.ref('cosas_feas').listAll();

    List<Map<String, String>> photos = [];

    List<Reference> elements = [];
    elements.addAll(feasResult.items);

    elements.sort((a, b) {
      String aDateString = a.name.split('_')[1].split('.').first;
      String bDateString = b.name.split('_')[1].split('.').first;

      DateTime aDate = DateTime.parse(aDateString);
      DateTime bDate = DateTime.parse(bDateString);

      return bDate.compareTo(aDate);
    });

    for (var item in elements) {
      String fileName = item.name;
      if (fileName.startsWith(username)) {
        String url = await item.getDownloadURL();
        String date = fileName.split('_')[1].split('.').first;

        DateTime parsedDate = DateTime.parse(date);
        String formattedDate = '${parsedDate.day}/${parsedDate.month}/${parsedDate.year} ${parsedDate.hour}:${parsedDate.minute}';

        photos.add({
          'url': url,
          'date': formattedDate,
        });
      }
    }

    setState(() {
      userPhotos = photos;
      isLoading = false; // Finaliza la carga
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6200EA),
      appBar: AppBar(
        title: const Text("Cosas Feas", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF3700B3),
        elevation: 0,
      ),
      body: Stack(
        children: [
          _buildBackgroundEffects(),
          Column(
            children: [
              Expanded(
                child: _buildPhotoList().animate().fadeIn(duration: 600.ms, delay: 300.ms),
              ),
              _buildActionButtons().animate().fadeIn(duration: 600.ms),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundEffects() {
    return Stack(
      children: [
        Positioned(
          top: -100,
          right: -100,
          child: Container(
            height: 200,
            width: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.1),
            ),
          ).animate().scale(duration: 1.seconds, curve: Curves.easeInOut),
        ),
        Positioned(
          bottom: -50,
          left: -50,
          child: Container(
            height: 150,
            width: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.1),
            ),
          ).animate().scale(duration: 1.5.seconds, curve: Curves.easeInOut),
        ),
        Positioned(
          top: 150,
          left: 100,
          child: Container(
            height: 100,
            width: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.deepPurpleAccent.withOpacity(0.1),
            ),
          ).animate().scale(duration: 1.2.seconds, curve: Curves.easeInOut),
        ),
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(color: Colors.transparent),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildIconButton(Icons.camera_alt, "Tomar Foto", () => uploadPhotos(context, fromCamera: true)),
          _buildIconButton(Icons.photo_library, "Seleccionar Fotos", () => uploadPhotos(context, fromCamera: false)),
          _buildIconButton(Icons.favorite, "Ver Fotos", () => Navigator.pushNamed(context, '/verFotosFeas')),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon, String tooltip, VoidCallback onPressed) {
    return IconButton(
      icon: Icon(icon, color: Colors.white),
      tooltip: tooltip,
      iconSize: 32,
      onPressed: onPressed,
    ).animate().fadeIn(duration: 500.ms).scale(duration: 500.ms, curve: Curves.easeOut);
  }

  Widget _buildPhotoList() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.white,
        ), // Indicador de carga
      );
    } else if (userPhotos.isEmpty) {
      return const Center(
        child: Text(
          "No has subido fotos aún",
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ).animate().fadeIn(duration: 600.ms);
    } else {
      return ListView.builder(
        itemCount: userPhotos.length,
        itemBuilder: (context, index) {
          return Card(
            color: Colors.deepPurple[200],
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                  child: Image.network(userPhotos[index]['url']!)
                      .animate()
                      .fadeIn(duration: 800.ms, curve: Curves.easeIn)
                      .scale(duration: 800.ms, curve: Curves.easeOut),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    'Fecha: ${userPhotos[index]['date']}',
                    style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 600.ms, delay: (index * 100).ms);
        },
      );
    }
  }
}
