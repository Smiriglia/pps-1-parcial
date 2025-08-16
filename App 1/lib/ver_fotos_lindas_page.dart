import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:fl_chart/fl_chart.dart';

class VerFotosLindasPage extends StatefulWidget {
  const VerFotosLindasPage({super.key});

  @override
  VerFotosLindasPageState createState() => VerFotosLindasPageState();
}

class VerFotosLindasPageState extends State<VerFotosLindasPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  List<Map<String, String>> imageInfo = [];

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  Future<void> _loadImages() async {
    ListResult result = await _storage.ref('cosas_lindas').listAll();
    List<Map<String, String>> info = [];

    for (var item in result.items) {
      String url = await item.getDownloadURL();
      String fileName = item.name;
      List<String> parts = fileName.split('_');
      String userName = parts[0];
      String dateTimePart =
          parts.length > 1 ? parts[1].split('.')[0] : 'Fecha desconocida';
      DateTime parsedDate = DateTime.parse(dateTimePart);
      String formattedDate =
          '${parsedDate.day}/${parsedDate.month}/${parsedDate.year} ${parsedDate.hour}:${parsedDate.minute}';

      info.add({'url': url, 'user': userName, 'date': formattedDate});
    }

    setState(() {
      imageInfo = info.reversed.toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text('Cosas Lindas',
              style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: const Color.fromARGB(255, 186, 98, 240),
          elevation: 0,
          bottom: TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: const Color.fromARGB(255, 35, 35, 35),
            tabs: [
              Tab(
                icon: Icon(Icons.photo_library),
                text: 'Listado',
              ),
              Tab(icon: Icon(Icons.bar_chart), text: 'Gráfico'),
            ],
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color.fromARGB(255, 186, 98, 240),
                const Color.fromARGB(255, 103, 39, 176),
              ],
            ),
          ),
          child: TabBarView(
            children: [
              _buildPhotoList(),
              _buildPieChart(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoList() {
    if (imageInfo.isEmpty) {
      return Center(child: CircularProgressIndicator(color: Colors.deepPurple));
    }
    return ListView.builder(
      itemCount: imageInfo.length,
      itemBuilder: (context, index) {
        return Card(
          elevation: 4,
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                child: Image.network(
                  imageInfo[index]['url']!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
              ListTile(
                title: Text(
                  '${imageInfo[index]['user']}',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('Fecha: ${imageInfo[index]['date']}'),
                trailing: ElevatedButton.icon(
                  icon: Icon(Icons.thumb_up),
                  label: Text('Votar'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.deepPurple,
                  ),
                  onPressed: () => _votePhoto(imageInfo[index]['url']!),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPieChart() {
    return StreamBuilder(
      stream: _firestore.collection('votos_fotos_lindas').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(
            child: CircularProgressIndicator(color: Colors.deepPurple),
          );
        }

        var documents = snapshot.data!.docs;

        if (documents.isEmpty) {
          return Center(
            child: Text(
              'No hay votos aún.',
              style: TextStyle(fontSize: 18, color: Colors.white),
            ),
          );
        }

        int totalVotes = 0;
        List<PieChartSectionData> sections = [];
        List<Widget> legendWidgets = [];
        int index = 0;

        // Colores para el gráfico
        List<Color> chartColors = [
          Colors.red,
          Colors.blue,
          Colors.green,
          Colors.orange,
          Colors.purple,
          Colors.brown,
          Colors.pink
        ];

        // Procesamos los datos de las imágenes
        for (var doc in documents) {
          var voteData = doc.data() as Map<String, dynamic>;
          int votos = voteData['votos'] ?? 0;
          totalVotes += votos;
        }

        // Crear secciones del gráfico
        for (var doc in documents) {
          var voteData = doc.data() as Map<String, dynamic>;
          var votos = voteData['votos'] ?? 0;
          double percentage = (votos / totalVotes) * 100;
          Color color = chartColors[index % chartColors.length];
          String imageName = doc.id;

          sections.add(
            PieChartSectionData(
              value: votos.toDouble(),
              title: '${percentage.toStringAsFixed(1)}%',
              radius: 100,
              color: color,
              titleStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 14,
              ),
              titlePositionPercentageOffset: 0.55,
            ),
          );

          // Añadir leyenda
          legendWidgets.add(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, color: color, size: 12),
                const SizedBox(width: 8),
                Text(
                  "$imageName [${percentage.toStringAsFixed(1)}%]",
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          );

          index++;
        }

        return Column(
          children: [
            Expanded(
              child: PieChart(
                PieChartData(
                  sections: sections,
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  pieTouchData: PieTouchData(touchCallback:
                      (FlTouchEvent event, PieTouchResponse? pieTouchResponse) {
                    if (pieTouchResponse != null) {
                      print(
                          'Touched section index: ${pieTouchResponse.touchedSection!.touchedSectionIndex}');
                    }
                  }),
                ),
              ),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: legendWidgets,
            ),
          ],
        );
      },
    );
  }

  void _showAlreadyVotedAlert() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Voto duplicado'),
          content: const Text('Ya has votado por esta imagen.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  String _extractImageName(String url) {
    var uri = Uri.parse(url);
    var pathSegments = uri.pathSegments;

    // Tomamos solo el último segmento del path
    var imageName =
        pathSegments.last.split('/').last.split('%2F').last.split('?').first;

    return imageName;
  }

  void _votePhoto(String photoUrl) async {
    var userId = _auth.currentUser!.uid;
    var imageName = _extractImageName(photoUrl);
    var votacionRef =
        _firestore.collection('votos_fotos_lindas').doc(imageName);

    try {
      await _firestore.runTransaction((transaction) async {
        var voteSnapshot = await transaction.get(votacionRef);

        if (voteSnapshot.exists) {
          var voteData = voteSnapshot.data();

          // Verificar si el usuario ya ha votado por esta imagen
          List<dynamic>? voters = voteData?['voters'];
          if (voters != null && voters.contains(userId)) {
            // Si ya votó, lanzar excepción para mostrar alerta
            throw Exception('already_voted');
          }

          // Si no ha votado, actualizar la lista de votantes y aumentar el número de votos
          var currentVotes = voteData?['votos'] ?? 0;
          transaction.update(votacionRef, {
            'votos': currentVotes + 1,
            'voters': FieldValue.arrayUnion([userId])
          });
        } else {
          // Si el documento no existe, crear uno con el primer voto
          transaction.set(votacionRef, {
            'votos': 1,
            'voters': [userId]
          });
        }
      });

      // Mostrar mensaje de éxito
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Voto registrado exitosamente!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (e.toString().contains('already_voted')) {
        // Mostrar alerta de voto duplicado
        _showAlreadyVotedAlert();
      } else {
        // Manejar otros errores
        print('Error al actualizar votos: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al registrar el voto. Inténtalo de nuevo.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
