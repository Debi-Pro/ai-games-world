import 'package:flutter/material.dart';
import 'dart:collection';

class JugState {
  int a;
  int b;

  JugState(this.a, this.b);

  String key() => "$a,$b";
}

class WaterJugScreen extends StatefulWidget {
  const WaterJugScreen({super.key});

  @override
  State<WaterJugScreen> createState() => _WaterJugScreenState();
}

class _WaterJugScreenState extends State<WaterJugScreen> {

  int jugA = 0;
  int jugB = 0;

  final int capA = 4;
  final int capB = 3;

  final int goal = 2;

  int moves = 0;

  void fillA() {
    setState(() {
      jugA = capA;
      moves++;
    });
    checkWin();
  }

  void fillB() {
    setState(() {
      jugB = capB;
      moves++;
    });
    checkWin();
  }

  void emptyA() {
    setState(() {
      jugA = 0;
      moves++;
    });
  }

  void emptyB() {
    setState(() {
      jugB = 0;
      moves++;
    });
  }

  void pourAToB() {
    int space = capB - jugB;
    int transfer = jugA < space ? jugA : space;

    setState(() {
      jugA -= transfer;
      jugB += transfer;
      moves++;
    });

    checkWin();
  }

  void pourBToA() {
    int space = capA - jugA;
    int transfer = jugB < space ? jugB : space;

    setState(() {
      jugB -= transfer;
      jugA += transfer;
      moves++;
    });

    checkWin();
  }

  void checkWin() {
    if (jugA == goal || jugB == goal) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("🎉 Success"),
          content: Text("You measured $goal liters!"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                reset();
              },
              child: const Text("Play Again"),
            )
          ],
        ),
      );
    }
  }

  void reset() {
    setState(() {
      jugA = 0;
      jugB = 0;
      moves = 0;
    });
  }

  // ---------------- AI SOLVER ----------------

  Future<void> autoSolve() async {

    Queue<JugState> queue = Queue();
    Map<String, String?> parent = {};

    JugState start = JugState(jugA, jugB);

    queue.add(start);
    parent[start.key()] = null;

    JugState? goalState;

    while(queue.isNotEmpty){

      JugState current = queue.removeFirst();

      if(current.a == goal || current.b == goal){
        goalState = current;
        break;
      }

      List<JugState> nextStates = [

        JugState(capA, current.b),
        JugState(current.a, capB),

        JugState(0, current.b),
        JugState(current.a, 0),

        JugState(
          current.a - (current.a < capB - current.b ? current.a : capB - current.b),
          current.b + (current.a < capB - current.b ? current.a : capB - current.b)
        ),

        JugState(
          current.a + (current.b < capA - current.a ? current.b : capA - current.a),
          current.b - (current.b < capA - current.a ? current.b : capA - current.a)
        )

      ];

      for(var s in nextStates){

        if(parent.containsKey(s.key())) continue;

        parent[s.key()] = current.key();
        queue.add(s);
      }
    }

    if(goalState == null) return;

    List<JugState> path = [];

    String? k = goalState.key();

    while(k != null){

      var p = k.split(',');

      path.add(
        JugState(
          int.parse(p[0]),
          int.parse(p[1]),
        )
      );

      k = parent[k];
    }

    path = path.reversed.toList();

    for(var step in path.skip(1)){

      await Future.delayed(const Duration(milliseconds:700));

      setState(() {
        jugA = step.a;
        jugB = step.b;
        moves++;
      });
    }

    checkWin();
  }

  Widget jugWidget(String label, int value, int cap) {

    return Column(
      children: [

        Text(label,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold)),

        const SizedBox(height: 10),

        Container(
          width: 80,
          height: 200,
          decoration: BoxDecoration(
            border: Border.all(width: 2),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.bottomCenter,
          child: Container(
            height: (value / cap) * 200,
            width: 80,
            color: Colors.blue,
          ),
        ),

        const SizedBox(height: 10),

        Text("$value / $cap L")
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Water Jug Problem"),
      ),

      body: Column(
        children: [

          const SizedBox(height: 10),

          Text("Moves: $moves"),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [

              jugWidget("Jug A", jugA, capA),
              jugWidget("Jug B", jugB, capB),

            ],
          ),

          const SizedBox(height: 20),

          Wrap(
            spacing: 10,
            children: [

              ElevatedButton(onPressed: fillA, child: const Text("Fill A")),
              ElevatedButton(onPressed: fillB, child: const Text("Fill B")),

              ElevatedButton(onPressed: emptyA, child: const Text("Empty A")),
              ElevatedButton(onPressed: emptyB, child: const Text("Empty B")),

              ElevatedButton(onPressed: pourAToB, child: const Text("A → B")),
              ElevatedButton(onPressed: pourBToA, child: const Text("B → A")),

              ElevatedButton(
                onPressed: autoSolve,
                child: const Text("🤖 Auto Solve"),
              ),

            ],
          ),

          const SizedBox(height: 20),

        ],
      ),
    );
  }
}
