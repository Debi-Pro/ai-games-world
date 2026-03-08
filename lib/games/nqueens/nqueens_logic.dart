import 'dart:math';

class NQueensLogic {
  int size = 8;
  List<int> queens = [];

  void generateRandom(int n) {
    size = n;
    queens = List.generate(size, (_) => -1);

    final rand = Random();
    for (int col = 0; col < size; col++) {
      queens[col] = rand.nextInt(size);
    }
  }

  bool isSafe(int row, int col) {
    for (int c = 0; c < size; c++) {
      if (c == col) continue;
      int r = queens[c];

      if (r == row) return false;
      if ((r - row).abs() == (c - col).abs()) return false;
    }
    return true;
  }

  void placeQueen(int row, int col) {
    queens[col] = row;
  }
}
