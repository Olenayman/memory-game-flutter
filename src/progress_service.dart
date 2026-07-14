import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  static late SharedPreferences prefs;

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
  }

  static Future<void> completeLevel(int levelIndex) async {
    await prefs.setBool('level_$levelIndex', true);
  }

  static bool isLevelCompleted(int levelIndex) {
    return prefs.getBool('level_$levelIndex') ?? false;
  }
}
