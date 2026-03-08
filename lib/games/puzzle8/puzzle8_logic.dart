import 'dart:math';

class Puzzle8Logic {
  List<int> board = [];

  // Goal state
  final List<int> goal = [1,2,3,4,5,6,7,8,0];

  // Generate random solvable board based on difficulty
  void generateBoard(String difficulty) {
    board = List.from(goal);
    int shuffleMoves = _difficultyMoves(difficulty);

    final rand = Random();

    for (int i = 0; i < shuffleMoves; i++) {
      List<int> moves = possibleMoves();
      int swapIndex = moves[rand.nextInt(moves.length)];
      _swap(board.indexOf(0), swapIndex);
    }
  }

  int _difficultyMoves(String difficulty) {
    switch (difficulty) {
      case "Easy":
        return 10;
      case "Medium":
        return 25;
      case "Hard":
        return 50;
      case "Expert":
        return 80;
      default:
        return 20;
    }
  }

  List<int> possibleMoves() {
    int zero = board.indexOf(0);
    List<int> moves = [];

    int row = zero ~/ 3;
    int col = zero % 3;

    if (row > 0) moves.add(zero - 3);
    if (row < 2) moves.add(zero + 3);
    if (col > 0) moves.add(zero - 1);
    if (col < 2) moves.add(zero + 1);

    return moves;
  }

  bool moveTile(int index) {
    int zero = board.indexOf(0);
    if (possibleMoves().contains(index)) {
      _swap(zero, index);
      return true;
    }
    return false;
  }

  void _swap(int a, int b) {
    int temp = board[a];
    board[a] = board[b];
    board[b] = temp;
  }

  bool isSolved() {
    for (int i = 0; i < board.length; i++) {
      if (board[i] != goal[i]) return false;
    }
    return true;
  }
}

