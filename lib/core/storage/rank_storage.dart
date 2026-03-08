import 'package:shared_preferences/shared_preferences.dart';

class RankStorage {

  static Future<void> saveBest(String game,int moves) async {
    final prefs = await SharedPreferences.getInstance();
    int best = prefs.getInt(game) ?? 9999;

    if(moves < best){
      await prefs.setInt(game,moves);
    }
  }

  static Future<int?> getBest(String game) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(game);
  }
}
