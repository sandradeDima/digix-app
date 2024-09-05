import 'package:flutter/material.dart';



class PruebaPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Text('Revelación de Carta'),
        ),
        body: Container(
          width: double.infinity,
          height: 800,
          child: Center(
            child: PokerCard(),
          ),
        ),
      ),
    );
  }
}

class PokerCard extends StatefulWidget {
  @override
  _PokerCardState createState() => _PokerCardState();
}

class _PokerCardState extends State<PokerCard> {
  double cardHeight = 100.0;
  bool isRevealed = false;

  void _revealCard() {
    setState(() {
      isRevealed = true;
      cardHeight = 200.0; // Altura completa de la carta revelada
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: (details) {
        // Detecta el arrastre hacia arriba
        if (details.delta.dy < 0) {
          _revealCard();
        }
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        height: 80021,
        child: Card(
          elevation: 4.0,
          margin: EdgeInsets.all(16.0),
          child: Container(
            padding: EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  isRevealed ? 'As de Corazones' : 'Carta Oculta',
                  style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8.0),
                Image.asset(
                  isRevealed ? 'assets/images/carta_verde.png' : 'assets/images/carta_verde.png',
                  height: 100.0,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}