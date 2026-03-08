class Puzzle8Heuristics {

  static int misplaced(List<int> board){
    int count = 0;
    for(int i=0;i<9;i++){
      if(board[i] != 0 && board[i] != i+1){
        count++;
      }
    }
    return count;
  }

  static int manhattan(List<int> board){
    int dist = 0;

    for(int i=0;i<9;i++){
      int val = board[i];
      if(val==0) continue;

      int goalRow = (val-1)~/3;
      int goalCol = (val-1)%3;

      int row = i~/3;
      int col = i%3;

      dist += (goalRow-row).abs() + (goalCol-col).abs();
    }
    return dist;
  }
}
