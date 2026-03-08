import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/effects/graffiti_effect.dart';
import '../../core/ui/ai_feedback.dart';
import '../../core/ui/ai_voice.dart';

class NQueensScreen extends StatefulWidget {
  const NQueensScreen({super.key});

  @override
  State<NQueensScreen> createState() => _NQueensScreenState();
}

class _NQueensScreenState extends State<NQueensScreen> {

  int size = 8;
  List<int> queens = [];

  int moves = 0;
  int seconds = 0;
  int conflicts = 0;

  bool showGraffiti = false;
  bool solving = false;

  Timer? timer;

  @override
  void initState(){
    super.initState();
    startGame();
  }

  void startGame(){
    queens = List.filled(size,-1);
    moves = 0;
    conflicts = 0;
    seconds = 0;

    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds:1),(_){
      setState(()=>seconds++);
    });
  }

  // ⭐ TRUE CONFLICT CHECK
  bool isSafe(int row,int col){

    for(int c=0;c<size;c++){
      if(c==col) continue;

      int r = queens[c];
      if(r==-1) continue;

      if(r==row) return false;
      if((r-row).abs()==(c-col).abs()) return false;
    }
    return true;
  }

  int totalConflicts(){
    int count=0;

    for(int c=0;c<size;c++){
      int r=queens[c];
      if(r==-1) continue;

      if(!isSafe(r,c)) count++;
    }
    return count;
  }

  void place(int row,int col){

    if(solving) return;

    queens[col]=row;
    moves++;

    setState(()=>conflicts = totalConflicts());
    if(conflicts > 0){
  AIFeedback.show(context,"⚠️ Conflict detected");
  AIVoice.speak("Conflict detected");
}else{
  AIVoice.speak("Good placement");
}

    checkWin();
  }

  // ⭐ PHITS SOLVER WITH ANIMATION
  Future<bool> solve(int col) async {

    if(col>=size) return true;

    List<int> rows = List.generate(size,(i)=>i);

    // heuristic order: safe rows first
    rows.sort((a,b){
      int ca = isSafe(a,col)?0:1;
      int cb = isSafe(b,col)?0:1;
      return ca.compareTo(cb);
    });

    for(int row in rows){

      queens[col]=row;

      setState(()=>conflicts=totalConflicts());

      await Future.delayed(const Duration(milliseconds:120));

      if(isSafe(row,col)){
        if(await solve(col+1)) return true;
      }
    }

    queens[col]=-1;
    return false;
  }

  Future<void> autoSolve() async{

    solving=true;
    queens = List.filled(size,-1);
    setState(()=>conflicts=0);

    await solve(0);

    solving=false;

    checkWin();
  }

  // ⭐ WIN SYSTEM
  Future<void> checkWin() async{

    if(!queens.contains(-1) && conflicts==0){

      timer?.cancel();

      setState(()=>showGraffiti=true);

      await Future.delayed(const Duration(seconds:2));

      if(!mounted) return;

      showDialog(
        context: context,
        builder:(_)=>AlertDialog(
          title: const Text("🎉 YOU WON"),
          content: Text("Solved $size-Queens perfectly!"),
          actions:[
            TextButton(
              onPressed:(){
                Navigator.pop(context);
                setState(()=>showGraffiti=false);
                startGame();
              },
              child: const Text("Next"),
            )
          ],
        ),
      );
    }
  }

  void chooseSize(){

    showDialog(
      context: context,
      builder:(c){
        return AlertDialog(
          title: const Text("Select Size"),
          content: Wrap(
            spacing:10,
            children: List.generate(9,(i){

              int n=i+4;

              return ElevatedButton(
                onPressed:(){
                  Navigator.pop(context);
                  setState(()=>size=n);
                  startGame();
                },
                child: Text("$n"),
              );
            }),
          ),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context){

    return Scaffold(
      backgroundColor: const Color(0xFF070B18),
      appBar: AppBar(
        iconTheme: const IconThemeData(color:Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: ()=>Navigator.pop(context),
        ),
        title: Text("N Queens AI  ($size x $size)"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: Stack(
        children:[

          Column(
            children:[

              const SizedBox(height:10),

              Text(
                "Moves:$moves   Time:${seconds}s   Conflicts:$conflicts",
                style: const TextStyle(color:Colors.white),
              ),

              Expanded(
                child: GridView.builder(
                  itemCount:size*size,
                  gridDelegate:
                  SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount:size,
                  ),
                  itemBuilder:(c,i){

                    int row=i~/size;
                    int col=i%size;

                    bool hasQ = queens[col]==row;
                    bool bad = hasQ && !isSafe(row,col);

                    return GestureDetector(
                      onTap:()=>place(row,col),
                      child:Container(
                        decoration:BoxDecoration(
                          color:(row+col)%2==0
                              ? const Color(0xFF1E2A44)
                              : const Color(0xFF101623),
                          border: bad
                              ? Border.all(color:Colors.red,width:2)
                              : null,
                        ),
                        child:Center(
                          child:Text(
                            hasQ?"👑":"",
                            style: const TextStyle(fontSize:28),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children:[
                  ElevatedButton(
                    onPressed:autoSolve,
                    child: const Text("🤖 PHITS Solve"),
                  ),
                  const SizedBox(width:10),
                  ElevatedButton(
                    onPressed:chooseSize,
                    child: const Text("📐 Size"),
                  ),
                ],
              ),

              const SizedBox(height:15),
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
