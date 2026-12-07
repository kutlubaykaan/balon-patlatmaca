import 'package:shared_preferences/shared_preferences.dart';

import '../game/game_controller.dart';

/// Her mod için en iyi skoru cihazda saklar.
class ScoreStore {
  static String _key(GameMode m) => 'best_${m.name}';

  static Future<int> best(GameMode m) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_key(m)) ?? 0;
  }

  /// Skor rekor ise kaydeder ve true döner.
  static Future<bool> submit(GameMode m, int score) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_key(m)) ?? 0;
    if (score > current) {
      await prefs.setInt(_key(m), score);
      return true;
    }
    return false;
  }
}
