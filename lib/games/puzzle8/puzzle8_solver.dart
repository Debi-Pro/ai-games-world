import 'dart:collection';

class Puzzle8Solver {

  static List<List<int>> solve(List<int> start) {
    final goal = [1,2,3,4,5,6,7,8,0];

    Queue<List<int>> queue = Queue();
    Map<String,String?> parent = {};

    queue.add(start);
    parent[start.toString()] = null;

    while(queue.isNotEmpty){
      var current = queue.removeFirst();

      if(current.toString() == goal.toString()){
        return _reconstruct(parent,current);
      }

      for(var next in _neighbors(current)){
        if(!parent.containsKey(next.toString())){
          parent[next.toString()] = current.toString();
          queue.add(next);
        }
      }
    }

    return [];
  }

  static List<List<int>> _neighbors(List<int> board){
    int zero = board.indexOf(0);
    List<List<int>> result = [];

    List<int> dirs = [-3,3,-1,1];

    for(int d in dirs){
      int n = zero + d;
      if(n>=0 && n<9){
        List<int> copy = List.from(board);
        int temp = copy[zero];
        copy[zero] = copy[n];
        copy[n] = temp;
        result.add(copy);
      }
    }
    return result;
  }

  static List<List<int>> _reconstruct(
      Map<String,String?> parent, List<int> end){

    List<List<int>> path = [];
    String? cur = end.toString();

    while(cur!=null){
      path.add(_parse(cur));
      cur = parent[cur];
    }

    return path.reversed.toList();
  }

  static List<int> _parse(String s){
    return s.replaceAll('[','')
        .replaceAll(']','')
        .split(',')
        .map((e)=>int.parse(e.trim()))
        .toList();
  }
}

