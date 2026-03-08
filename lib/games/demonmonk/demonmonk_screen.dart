import 'package:flutter/material.dart';
import 'dart:collection';

class RiverState {
  int monks;
  int demons;
  bool boatLeft;

  RiverState(this.monks, this.demons, this.boatLeft);

  String key() {
    return "$monks,$demons,$boatLeft";
  }
}

class DemonMonkScreen extends StatefulWidget {
  const DemonMonkScreen({super.key});

  @override
  State<DemonMonkScreen> createState() => _DemonMonkScreenState();
}

class _DemonMonkScreenState extends State<DemonMonkScreen> {

  int monksLeft = 3;
  int demonsLeft = 3;
  bool boatLeft = true;

  int moves = 0;

  // ---------------- RULE CHECK ----------------

  bool illegal(int monks, int demons) {
    int monksRight = 3 - monks;
    int demonsRight = 3 - demons;

    if (monks > 0 && demons > monks) return true;
    if (monksRight > 0 && demonsRight > monksRight) return true;

    return false;
  }

  // ---------------- MOVE ----------------

  void move(int monks, int demons) {

    if (monks + demons == 0 || monks + demons > 2) return;

    int newMonks = monksLeft;
    int newDemons = demonsLeft;

    if (boatLeft) {
      newMonks -= monks;
      newDemons -= demons;
    } else {
      newMonks += monks;
      newDemons += demons;
    }

    if (newMonks < 0 || newDemons < 0) return;
    if (newMonks > 3 || newDemons > 3) return;

    if (illegal(newMonks, newDemons)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Unsafe crossing!")),
      );
      return;
    }

    setState(() {
      monksLeft = newMonks;
      demonsLeft = newDemons;
      boatLeft = !boatLeft;
      moves++;
    });

    checkWin();
  }

  // ---------------- AUTO SOLVER ----------------

  Future<void> autoSolve() async {

    Queue<RiverState> queue = Queue();
    Map<String, String?> parent = {};

    RiverState start = RiverState(monksLeft, demonsLeft, boatLeft);

    queue.add(start);
    parent[start.key()] = null;

    List<List<int>> movesList = [
      [1,0],
      [2,0],
      [0,1],
      [0,2],
      [1,1]
    ];

    RiverState? goal;

    while(queue.isNotEmpty){

      RiverState current = queue.removeFirst();

      if(current.monks == 0 && current.demons == 0 && !current.boatLeft){
        goal = current;
        break;
      }

      for(var m in movesList){

        int nm = current.boatLeft
            ? current.monks - m[0]
            : current.monks + m[0];

        int nd = current.boatLeft
            ? current.demons - m[1]
            : current.demons + m[1];

        bool nb = !current.boatLeft;

        if(nm < 0 || nd < 0 || nm > 3 || nd > 3) continue;
        if(illegal(nm, nd)) continue;

        RiverState next = RiverState(nm, nd, nb);

        if(parent.containsKey(next.key())) continue;

        parent[next.key()] = current.key();
        queue.add(next);
      }
    }

    if(goal == null) return;

    List<RiverState> path = [];

    String? k = goal.key();

    while(k != null){

      var p = k.split(',');

      path.add(
        RiverState(
          int.parse(p[0]),
          int.parse(p[1]),
          p[2] == "true"
        )
      );

      k = parent[k];
    }

    path = path.reversed.toList();

    for(var step in path.skip(1)){

      await Future.delayed(const Duration(milliseconds:700));

      setState(() {
        monksLeft = step.monks;
        demonsLeft = step.demons;
        boatLeft = step.boatLeft;
        moves++;
      });
    }

    checkWin();
  }

  // ---------------- WIN CHECK ----------------

  void checkWin() {
    if (monksLeft == 0 && demonsLeft == 0 && !boatLeft) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("🎉 You Win!"),
          content: const Text("All monks crossed safely."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                resetGame();
              },
              child: const Text("Play Again"),
            )
          ],
        ),
      );
    }
  }

  // ---------------- RESET ----------------

  void resetGame() {
    setState(() {
      monksLeft = 3;
      demonsLeft = 3;
      boatLeft = true;
      moves = 0;
    });
  }

  // ---------------- UI SIDE ----------------

  Widget side(String label, int monks, int demons) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [

        Text(label,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold)),

        const SizedBox(height: 10),

        Text("🧘" * monks, style: const TextStyle(fontSize: 28)),
        Text("😈" * demons, style: const TextStyle(fontSize: 28)),
      ],
    );
  }

  // ---------------- BUILD ----------------

  @override
  Widget build(BuildContext context) {

    int monksRight = 3 - monksLeft;
    int demonsRight = 3 - demonsLeft;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Demon & Monk"),
      ),

      body: Column(
        children: [

          const SizedBox(height: 10),

          Text("Moves: $moves"),

          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [

                side("Left", monksLeft, demonsLeft),

                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("🌊 River"),
                    const SizedBox(height: 10),
                    Text(
                      boatLeft ? "🚣 Boat Left" : "🚣 Boat Right",
                      style: const TextStyle(fontSize: 20),
                    )
                  ],
                ),

                side("Right", monksRight, demonsRight),
              ],
            ),
          ),

          Wrap(
            spacing: 10,
            children: [

              ElevatedButton(
                onPressed: () => move(1, 0),
                child: const Text("🧘"),
              ),

              ElevatedButton(
                onPressed: () => move(2, 0),
                child: const Text("🧘🧘"),
              ),

              ElevatedButton(
                onPressed: () => move(0, 1),
                child: const Text("😈"),
              ),

              ElevatedButton(
                onPressed: () => move(0, 2),
                child: const Text("😈😈"),
              ),

              ElevatedButton(
                onPressed: () => move(1, 1),
                child: const Text("🧘😈"),
              ),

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
