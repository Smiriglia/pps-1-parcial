import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'memory_game.dart';
import 'LeaderboardPage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  static List<Widget> _widgetOptions = <Widget>[
    DifficultySelectionPage(),
    LeaderboardPage(),
    SettingsPage(),
  ];

  void _onItemTapped(int index) {
    if (index == 2) {
      FirebaseAuth.instance.signOut();
      Navigator.pushReplacementNamed(context, '/login');
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Juego de Memoria'),
        backgroundColor: Colors.teal,
      ),
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.play_arrow),
            label: 'Jugar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard),
            label: 'Puntuaciones',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.logout),
            label: 'Salir',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.teal[700],
        onTap: _onItemTapped,
      ),
    );
  }
}

class DifficultySelectionPage extends StatelessWidget {
  const DifficultySelectionPage({super.key});

  void _navigateToGame(BuildContext context, String difficulty) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MemoryGame(difficulty: difficulty),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> difficulties = [
      {'level': 'Fácil', 'description': 'Animales'},
      {'level': 'Medio', 'description': 'Herramientas'},
      {'level': 'Difícil', 'description': 'Frutas'},
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: difficulties.length,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          elevation: 4.0,
          child: ListTile(
            leading: Icon(
              Icons.extension,
              color: Colors.teal,
              size: 40,
            ),
            title: Text(
              difficulties[index]['level']!,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(difficulties[index]['description']!),
            onTap: () {
              _navigateToGame(context, difficulties[index]['level']!);
            },
          ),
        );
      },
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // En este ejemplo, la página de configuración solo contiene un botón para salir
    return Center(
      child: ElevatedButton(
        onPressed: () {
          FirebaseAuth.instance.signOut();
          Navigator.pushReplacementNamed(context, '/login');
        },
        child: Text('Cerrar Sesión'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.teal,
          textStyle: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
