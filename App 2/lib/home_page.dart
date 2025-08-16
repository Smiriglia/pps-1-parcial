import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:audioplayers/audioplayers.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

enum Category { animals, colors, numbers }

class _HomePageState extends State<HomePage> {
  String currentLanguage = 'ES';
  Category currentCategory = Category.animals;
  AudioPlayer audioPlayer = AudioPlayer();

  void _playAudio(int index) {
    String assetPath = '';
    String suffix = currentLanguage.toUpperCase();

    switch (currentCategory) {
      case Category.animals:
        List<String> animalSounds = [
          'audios/animales/Caballo$suffix.m4a',
          'audios/animales/Elefante$suffix.m4a',
          'audios/animales/Gato$suffix.m4a',
          'audios/animales/Leon$suffix.m4a',
          'audios/animales/Paloma$suffix.m4a',
          'audios/animales/Perro$suffix.m4a',
        ];
        assetPath = animalSounds[index];
        break;
      case Category.colors:
        List<String> colorSounds = [
          'audios/colores/Amarillo$suffix.m4a',
          'audios/colores/Azul$suffix.m4a',
          'audios/colores/Blanco$suffix.m4a',
          'audios/colores/Negro$suffix.m4a',
          'audios/colores/Rojo$suffix.m4a',
          'audios/colores/Verde$suffix.m4a',
        ];
        assetPath = colorSounds[index];
        break;
      case Category.numbers:
        List<String> numberSounds = [
          'audios/numeros/Uno$suffix.m4a',
          'audios/numeros/Dos$suffix.m4a',
          'audios/numeros/Tres$suffix.m4a',
          'audios/numeros/Cuatro$suffix.m4a',
          'audios/numeros/Cinco$suffix.m4a',
          'audios/numeros/Seis$suffix.m4a',
        ];
        assetPath = numberSounds[index];
        break;
    }

    print("Ruta del audio: $assetPath");
    audioPlayer.play(AssetSource(assetPath));
  }

  Widget _getIconForCategory(Category category, int index) {
    switch (category) {
      case Category.animals:
        List<String> animalImages = [
          'assets/caballo.png',
          'assets/elefante.png',
          'assets/gato.png',
          'assets/leon.png',
          'assets/paloma.png',
          'assets/perro.png',
        ];
        return Image.asset(
          animalImages[index],
          fit: BoxFit.contain,
        );
      case Category.colors:
        List<Color> colorList = [
          Colors.yellow,
          Colors.blue,
          Colors.white,
          Colors.black,
          Colors.red,
          Colors.green,
        ];
        return Container(
          color: colorList[index],
        );
      case Category.numbers:
        List<String> numberTexts = ['1', '2', '3', '4', '5', '6'];
        return Center(
          child: Text(
            numberTexts[index],
            style: TextStyle(
              fontSize: 80,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      default:
        return Icon(Icons.error);
    }
  }

  void _selectLanguage(String languageCode) {
    setState(() {
      currentLanguage = languageCode;
    });
  }

  @override
  Widget build(BuildContext context) {
    int itemCount = 6;

    return Scaffold(
      appBar: AppBar(
        title:
            Text('Aprende Jugando', style: TextStyle(fontFamily: 'ComicSans')),
        backgroundColor: Colors.lightBlueAccent,
        actions: [
          PopupMenuButton<String>(
            onSelected: _selectLanguage,
            icon: ClipOval(
              child: Image.asset(
                'assets/${currentLanguage.toLowerCase()}_flag.png',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
              ),
            ),
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'ES',
                child: Row(
                  children: [
                    Image.asset('assets/es_flag.png', width: 24, height: 24),
                    SizedBox(width: 8),
                    Text('Español'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'GB',
                child: Row(
                  children: [
                    Image.asset('assets/gb_flag.png', width: 24, height: 24),
                    SizedBox(width: 8),
                    Text('Inglés'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'PT',
                child: Row(
                  children: [
                    Image.asset('assets/pt_flag.png', width: 24, height: 24),
                    SizedBox(width: 8),
                    Text('Portugués'),
                  ],
                ),
              ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.exit_to_app),
            onPressed: () {
              FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Container(
        color: Colors.lightBlueAccent,
        child: OrientationBuilder(
          builder: (context, orientation) {
            int crossAxisCount = _calculateCrossAxisCount(orientation, context);

            // Calculate sizes
            double screenWidth = MediaQuery.of(context).size.width;
            double screenHeight = MediaQuery.of(context).size.height;
            double padding = 16.0;
            double spacing = 16.0;

            // Calculate maximum width for the grid
            double maxGridWidth =
                orientation == Orientation.portrait ? 600.0 : 1000.0;

            // Calculate actual grid width
            double gridWidth = screenWidth > maxGridWidth
                ? maxGridWidth
                : screenWidth - (padding * 2);

            // Calculate rows needed
            int rows = (itemCount / crossAxisCount).ceil();

            // Calculate available height (excluding AppBar and BottomNavigationBar)
            double availableHeight = screenHeight -
                MediaQuery.of(context).padding.top -
                MediaQuery.of(context).padding.bottom -
                kToolbarHeight -
                kBottomNavigationBarHeight -
                (padding * 2);

            return Center(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: padding),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: gridWidth,
                      constraints: BoxConstraints(
                        maxHeight: availableHeight,
                      ),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.all(padding),
                        itemCount: itemCount,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: spacing,
                          mainAxisSpacing: spacing,
                          childAspectRatio: 1,
                        ),
                        itemBuilder: (context, index) {
                          return ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueGrey.withOpacity(0.8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              elevation: 8,
                              padding: EdgeInsets.zero,
                            ),
                            onPressed: () {
                              _playAudio(index);
                            },
                            child: Container(
                              padding: EdgeInsets.all(8.0),
                              child:
                                  _getIconForCategory(currentCategory, index),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentCategory.index,
        onTap: (int index) {
          setState(() {
            currentCategory = Category.values[index];
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.pets),
            label: 'Animales',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.palette),
            label: 'Colores',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.format_list_numbered),
            label: 'Números',
          ),
        ],
        backgroundColor: Colors.lightBlueAccent,
        selectedItemColor: Colors.yellow,
        unselectedItemColor: Colors.white,
        selectedLabelStyle:
            TextStyle(fontFamily: 'ComicSans', fontWeight: FontWeight.bold),
        unselectedLabelStyle: TextStyle(fontFamily: 'ComicSans'),
      ),
    );
  }

  int _calculateCrossAxisCount(Orientation orientation, BuildContext context) {
    if (orientation == Orientation.portrait) {
      return 2;
    } else {
      return 6;
    }
  }
}
