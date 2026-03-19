import 'package:flutter/material.dart';
import 'dart:async';

void main() => runApp(const MemoryGameApp());

class MemoryGameApp extends StatelessWidget {
  const MemoryGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MemoryGameScreen(),
    );
  }
}

class MemoryGameScreen extends StatefulWidget {
  @override
  _MemoryGameScreenState createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  List<Color> cardColors = [Colors.red, Colors.blue, Colors.red, Colors.blue];
  
  List<bool> cardFliped = [false, false, false, false];
  List<bool> cardMatched = [false, false, false, false];
  
  int? firstSelectedIndex;
  int attempts = 2;
  bool isProcessing = false;
  bool isGameOver = false;

  @override
  void initState() {
    super.initState();
    cardColors.shuffle(); 
  }
  void onCardTap(int index) {
    if (isProcessing  || cardFliped[index] || cardMatched[index])
      return;
    

    setState(() {
      cardFliped[index] = true;
    });

    if (firstSelectedIndex == null) {
      firstSelectedIndex = index;
    } else {  
      isProcessing = true;
      
      if (cardColors[firstSelectedIndex!] == cardColors[index]) {
        
        setState(() {
          cardMatched[firstSelectedIndex!] = true;
          cardMatched[index] = true;
          firstSelectedIndex = null;
          isProcessing = false;
        });
      } else {
        attempts --;
        if( attempts <= 0){
          setState(() {
            isGameOver = true;
          });
        }
       
        Timer(const Duration(seconds: 1), () {
          setState(() {
            cardFliped[firstSelectedIndex!] = false;
            cardFliped[index] = false;
            firstSelectedIndex = null;
            isProcessing = false;
          });
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Найди пару')),
      body: Column(
        children: [Text('Осталось попыток; $attempts', style: TextStyle(fontSize: 20)),
        if (isGameOver) Text('Вы проиграли', style: TextStyle(color:  Colors.red, fontSize: 25, fontWeight: FontWeight.bold)),
       Expanded(child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, 
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          itemCount: 4,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () => onCardTap(index),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return RotationTransition(
                    turns: child.key == const ValueKey('back') 
                        ? animation 
                        : Tween<double>(begin: 0.75, end: 1.0).animate(animation),
                    child: child,
                  );
                },
                child: cardFliped[index] || cardMatched[index]
                    ? _buildCardFront(index)
                    : _buildCardBack(),
              ),
            );
          },
        ),
       )
        ]
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() {
          cardFliped = [false, false, false, false];
          cardMatched = [false, false, false, false];
          cardColors.shuffle();
        }),
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildCardFront(int index) {
    return Container(
      key: const ValueKey('front'),
      decoration: BoxDecoration(
        color: cardColors[index],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [BoxShadow(color: const Color.fromARGB(255, 65, 64, 64), blurRadius: 4, offset: Offset(2, 2)),
        ],
      ),

    
    );
  }
  Widget _buildCardBack() {
    return Container(
      key: const ValueKey('back'),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 76, 165, 97),
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Center(
        child: Icon(Icons.help, size: 50, color: Colors.white),
      ),
    );
    
  }
}