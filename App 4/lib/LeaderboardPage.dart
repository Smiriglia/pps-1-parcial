import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  _LeaderboardPageState createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> _dificultades = ['Fácil', 'Medio', 'Difícil'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _dificultades.length, vsync: this);
  }

  Widget _buildLeaderboard(String dificultad) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('scores').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        List<Map<String, dynamic>> scoresList = [];

        for (var doc in snapshot.data!.docs) {
          var data = doc.data() as Map<String, dynamic>;
          var email = data['email'] ?? 'Anónimo';
          var userScores = data['scores'] as Map<String, dynamic>?;

          if (userScores != null && userScores.containsKey(dificultad)) {
            var difficultyScores = userScores[dificultad] as List<dynamic>;
            for (var scoreData in difficultyScores) {
              scoresList.add({
                'email': email,
                'time': scoreData['time'],
                'date': scoreData['date'],
              });
            }
          }
        }

        if (scoresList.isEmpty) {
          return Center(
            child: Text(
              'No hay puntuaciones para $dificultad',
              style: TextStyle(fontSize: 20),
            ),
          );
        }

        scoresList
            .sort((a, b) => (a['time'] as int).compareTo(b['time'] as int));

        return ListView.builder(
          itemCount: scoresList.length,
          itemBuilder: (context, index) {
            var score = scoresList[index];
            var displayName = score['email'].split('@')[0];

            return Card(
              margin: EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
              child: ListTile(
                leading: CircleAvatar(
                  child: Text('${index + 1}'),
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                ),
                title: Text(
                  displayName,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('Tiempo: ${score['time']} s'),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _dificultades.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Puntuaciones'),
          backgroundColor: Colors.teal,
          bottom: TabBar(
            controller: _tabController,
            tabs: _dificultades
                .map((dificultad) => Tab(text: dificultad))
                .toList(),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: _dificultades
              .map((dificultad) => _buildLeaderboard(dificultad))
              .toList(),
        ),
      ),
    );
  }
}
