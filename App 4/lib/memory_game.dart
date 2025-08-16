import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MemoryGame extends StatefulWidget {
  final String difficulty;

  MemoryGame({required this.difficulty});

  @override
  _MemoryGameState createState() => _MemoryGameState();
}

class _MemoryGameState extends State<MemoryGame> with TickerProviderStateMixin {
  late List<String> _images;
  late List<bool> _visible;
  late List<bool> _matched;
  int _previousIndex = -1;
  bool _canTap = true;
  int _pairsFound = 0;
  late Timer _timer;
  int _elapsedTime = 0;
  late String _userEmail;

  @override
  void initState() {
    super.initState();
    _initializeGame();
    _startTimer();
    _userEmail =
        FirebaseAuth.instance.currentUser?.email ?? 'anonimo@anonimo.com';
  }

  void _initializeGame() {
    int numPairs;
    String category;
    switch (widget.difficulty) {
      case 'Fácil':
        numPairs = 3;
        category = 'animales';
        break;
      case 'Medio':
        numPairs = 5;
        category = 'herramientas';
        break;
      case 'Difícil':
        numPairs = 8;
        category = 'frutas';
        break;
      default:
        numPairs = 3;
        category = 'animales';
    }

    _images = [];
    switch (category) {
      case 'animales':
        _images = ['cerdito.png', 'vaca.png', 'zorro.png'];
        break;
      case 'herramientas':
        _images = [
          'destornillador.png',
          'llave.png',
          'martillo.png',
          'sierra.png',
          'taladro.png'
        ];
        break;
      case 'frutas':
        _images = [
          'banana.png',
          'frutilla.png',
          'mango.png',
          'manzana.png',
          'naranja.png',
          'pera.png',
          'piña.png',
          'sandia.png'
        ];
        break;
    }

    _images = _images.take(numPairs).toList();
    _images = [..._images, ..._images];
    _images.shuffle();

    _images = _images.map((image) => 'assets/$category/$image').toList();

    _visible = List<bool>.filled(_images.length, false);
    _matched = List<bool>.filled(_images.length, false);
    _pairsFound = 0;
  }

  void _startTimer() {
    _elapsedTime = 0;
    _timer = Timer.periodic(Duration(seconds: 1), (Timer timer) {
      setState(() {
        _elapsedTime++;
      });
    });
  }

  void _stopTimer() {
    _timer.cancel();
  }

  void _onCardTapped(int index) async {
    if (!_canTap || _matched[index] || _visible[index]) return;

    setState(() {
      _visible[index] = true;
    });

    if (_previousIndex == -1) {
      _previousIndex = index;
    } else {
      _canTap = false;
      await Future.delayed(Duration(milliseconds: 800));
      if (_images[index] == _images[_previousIndex]) {
        setState(() {
          _matched[index] = true;
          _matched[_previousIndex] = true;
          _pairsFound++;
        });
        if (_pairsFound == _images.length ~/ 2) {
          _stopTimer();
          _saveResult();
          _showCompletionDialog();
        }
      } else {
        setState(() {
          _visible[index] = false;
          _visible[_previousIndex] = false;
        });
      }
      _previousIndex = -1;
      _canTap = true;
    }
  }

  void _saveResult() async {
    DocumentReference userDoc =
        FirebaseFirestore.instance.collection('scores').doc(_userEmail);

    DocumentSnapshot docSnapshot = await userDoc.get();

    if (docSnapshot.exists) {
      userDoc.update({
        'scores.${widget.difficulty}': FieldValue.arrayUnion([
          {
            'time': _elapsedTime,
            'date': DateTime.now(),
          }
        ])
      });
    } else {
      userDoc.set({
        'email': _userEmail,
        'scores': {
          widget.difficulty: [
            {
              'time': _elapsedTime,
              'date': DateTime.now(),
            }
          ]
        }
      });
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          '¡Felicidades!',
          style: TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
        ),
        content: Text('Has completado el juego en $_elapsedTime segundos.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: Text(
              'Aceptar',
              style: TextStyle(color: Colors.teal),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Widget _buildGrid(BoxConstraints constraints) {
    int gridCount;

    switch (widget.difficulty) {
      case 'Fácil':
        gridCount = 2;
        break;
      case 'Medio':
        gridCount = 2;
        break;
      case 'Difícil':
        gridCount = 4;
        break;
      default:
        gridCount = 2;
    }

    int numItems = _images.length;
    int numRows = (numItems + gridCount - 1) ~/ gridCount;

    double spacing = 8.0;
    double totalSpacingWidth = spacing * (gridCount - 1);
    double totalSpacingHeight = spacing * (numRows - 1);

    double gridWidth = constraints.maxWidth - (spacing * 2); // Subtract padding
    double gridHeight = constraints.maxHeight - (spacing * 2); // Subtract padding

    double cellWidth = (gridWidth - totalSpacingWidth) / gridCount;
    double cellHeight = (gridHeight - totalSpacingHeight) / numRows;

    double childAspectRatio = cellWidth / cellHeight;

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: gridCount,
        childAspectRatio: childAspectRatio,
        mainAxisSpacing: spacing,
        crossAxisSpacing: spacing,
      ),
      itemCount: _images.length,
      itemBuilder: (context, index) {
        return MemoryCard(
          imagePath: _images[index],
          isVisible: _visible[index] || _matched[index],
          onTap: () => _onCardTapped(index),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Nivel: ${widget.difficulty}'),
        backgroundColor: Colors.teal,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Tiempo: $_elapsedTime s',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: _buildGrid(constraints),
          );
        },
      ),
      backgroundColor: Colors.grey[200],
    );
  }
}

class MemoryCard extends StatefulWidget {
  final String imagePath;
  final bool isVisible;
  final VoidCallback onTap;

  MemoryCard({
    required this.imagePath,
    required this.isVisible,
    required this.onTap,
  });

  @override
  _MemoryCardState createState() => _MemoryCardState();
}

class _MemoryCardState extends State<MemoryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _flipAnimation;
  bool _flipped = false;

  @override
  void initState() {
    super.initState();
    _flipped = widget.isVisible;
    _controller = AnimationController(
      duration: Duration(milliseconds: 400),
      vsync: this,
    );

    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(_controller);

    if (_flipped) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(MemoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible != oldWidget.isVisible) {
      _flipped = widget.isVisible;
      if (_flipped) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _flipAnimation,
        builder: (context, child) {
          final angle = _flipAnimation.value * 3.1416;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: angle >= 1.5708 ? _buildFrontCard() : _buildBackCard(),
          );
        },
      ),
    );
  }

  Widget _buildFrontCard() {
    return Card(
      color: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Image.asset(
          widget.imagePath,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _buildBackCard() {
    return Card(
      color: Colors.teal,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Center(
        child: Icon(
          Icons.help_outline,
          color: Colors.white,
          size: 40,
        ),
      ),
    );
  }
}
