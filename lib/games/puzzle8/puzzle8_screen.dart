import 'dart:async';
import 'package:flutter/material.dart';
import 'puzzle8_logic.dart';
import 'puzzle8_solver.dart';
import '../../core/effects/graffiti_effect.dart';
import '../../core/storage/rank_storage.dart';
import '../../core/ai/puzzle8_heuristics.dart';

class Puzzle8Screen extends StatefulWidget {
  final String difficulty;
  const Puzzle8Screen({super.key, required this.difficulty});

  @override
  State<Puzzle8Screen> createState() => _Puzzle8ScreenState();
}

class _Puzzle8ScreenState extends State<Puzzle8Screen> {

  final Puzzle8Logic logic = Puzzle8Logic();

  int moves = 0;
  int level = 1;
  int seconds = 0;
  int bestScore = 0;

  bool showGraffiti=false;
  bool solving=false;
  bool warning=false;

  Timer? timer;

  @override
  void initState(){
    super.initState();
    loadBest();
    startLevel();
  }

  Future<void> loadBest() async{
    final best = await RankStorage.getBest("8Puzzle");
    setState(()=>bestScore = best ?? 0);
  }

  void startLevel(){
    logic.generateBoard(widget.difficulty);
    moves=0;
    seconds=0;

    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds:1), (_){
      setState(()=>seconds++);
    });
  }

  void tapTile(int index){

    if(solving) return;

    int before = Puzzle8Heuristics.manhattan(logic.board);

    if(logic.moveTile(index)){
      moves++;
    }

    int after = Puzzle8Heuristics.manhattan(logic.board);
    warning = after > before;

    setState((){});

    if(logic.isSolved()){
      winGame();
    }
  }

  Future<void> winGame() async {

    timer?.cancel();
    await RankStorage.saveBest("8Puzzle",moves);
    await loadBest();

    setState(()=>showGraffiti=true);

    await Future.delayed(const Duration(seconds:2));

    setState(() {
      showGraffiti=false;
      level++;
      startLevel();
    });
  }

  Future<void> autoSolve() async{

    solving=true;

    List<List<int>> path =
        Puzzle8Solver.solve(List.from(logic.board));

    for(var s in path){
      await Future.delayed(const Duration(milliseconds:250));
      setState(()=>logic.board=s);
    }

    solving=false;
    winGame();
  }

  @override
  void dispose(){
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){

    int h1 = Puzzle8Heuristics.misplaced(logic.board);
    int h2 = Puzzle8Heuristics.manhattan(logic.board);

    return Scaffold(
      backgroundColor: const Color(0xFF070B18),

      // ⭐ REAL BACK BUTTON
     appBar: AppBar(
  iconTheme: const IconThemeData(color: Colors.white),
  foregroundColor: Colors.white,
  leading: IconButton(
    icon: const Icon(Icons.arrow_back_ios_new),
    onPressed: () => Navigator.pop(context),
  ),
  title: Text("8 Puzzle | Level $level"),
  backgroundColor: Colors.transparent,
  elevation: 0,
),

      body: Stack(
        children:[

          Column(
            children:[

              // ⭐ GAME HUD PANEL
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.white.withOpacity(0.05),
                  border: Border.all(color: Colors.white24),
                ),
                child: Column(
                  children:[
                    Text(
                      "Moves: $moves   Time: ${seconds}s   Best: $bestScore",
                      style: const TextStyle(fontSize:18,color:Colors.white),
                    ),

                    const SizedBox(height:6),

                    Text(
                      "Misplaced: $h1   Manhattan: $h2",
                      style: const TextStyle(fontSize:16,color:Colors.white70),
                    ),

                    if(warning)
                      const Text(
                        "⚠️ Inefficient Move Detected",
                        style: TextStyle(color:Colors.redAccent),
                      ),
                  ],
                ),
              ),

              const SizedBox(height:10),

              // ⭐ PUZZLE BOARD
              Center(
                child:SizedBox(
                  width:300,
                  height:300,
                  child:GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount:9,
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount:3,
                    ),
                    itemBuilder:(c,i){

                      int value=logic.board[i];

                      return GestureDetector(
                        onTap:()=>tapTile(i),
                        child:AnimatedContainer(
                          duration: const Duration(milliseconds:200),
                          margin: const EdgeInsets.all(6),
                          decoration:BoxDecoration(
                            borderRadius:BorderRadius.circular(15),
                            color:value==0
                                ? Colors.transparent
                                : Colors.blueAccent,
                          ),
                          child:Center(
                            child:Text(
                              value==0?"":"$value",
                              style: const TextStyle(
                                  fontSize:28,
                                  fontWeight:FontWeight.bold),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height:20),

              // ⭐ BUTTON ROW
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children:[
                  ElevatedButton(
                    onPressed:autoSolve,
                    child: const Text("🤖 Auto Solve"),
                  ),
                  const SizedBox(width:10),
                  ElevatedButton(
                    onPressed:(){
                      setState(()=>startLevel());
                    },
                    child: const Text("🔄 New"),
                  ),
                  const SizedBox(width:10),
                  ElevatedButton(
                    onPressed:(){
                      setState(()=>level++);
                      startLevel();
                    },
                    child: const Text("🎯 Next Level"),
                  ),
                ],
              ),
            ],
          ),

          if(showGraffiti)
            const Positioned.fill(
              child: IgnorePointer(child: GraffitiEffect()),
            ),
        ],
      ),
    );
  }
}
