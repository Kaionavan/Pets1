import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PetState extends ChangeNotifier {
  static const double _hungerLossPerHour = 8;
  static const double _moodLossPerHour = 5;
  static const int feedCost = 5;
  static const int playReward = 3;

  String name = 'Питомец';
  double hunger = 100; // 100 = сытый, 0 = голодный
  double mood = 100; // 100 = радостный, 0 = грустный
  int coins = 20;
  DateTime _lastUpdate = DateTime.now();

  bool get isHungry => hunger < 30;
  bool get isSad => mood < 30;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    name = prefs.getString('name') ?? name;
    hunger = prefs.getDouble('hunger') ?? hunger;
    mood = prefs.getDouble('mood') ?? mood;
    coins = prefs.getInt('coins') ?? coins;
    final last = prefs.getInt('lastUpdate');
    if (last != null) {
      _lastUpdate = DateTime.fromMillisecondsSinceEpoch(last);
    }
    tick();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('name', name);
    await prefs.setDouble('hunger', hunger);
    await prefs.setDouble('mood', mood);
    await prefs.setInt('coins', coins);
    await prefs.setInt('lastUpdate', _lastUpdate.millisecondsSinceEpoch);
  }

  /// Пересчитывает голод и настроение по прошедшему времени.
  void tick() {
    final now = DateTime.now();
    final hours = now.difference(_lastUpdate).inSeconds / 3600.0;
    if (hours > 0) {
      hunger = (hunger - hours * _hungerLossPerHour).clamp(0, 100).toDouble();
      mood = (mood - hours * _moodLossPerHour).clamp(0, 100).toDouble();
      _lastUpdate = now;
    }
    notifyListeners();
    _save();
  }

  bool feed() {
    tick();
    if (coins < feedCost) return false;
    coins -= feedCost;
    hunger = (hunger + 30).clamp(0, 100).toDouble();
    mood = (mood + 5).clamp(0, 100).toDouble();
    notifyListeners();
    _save();
    return true;
  }

  void play() {
    tick();
    mood = (mood + 20).clamp(0, 100).toDouble();
    hunger = (hunger - 5).clamp(0, 100).toDouble();
    coins += playReward;
    notifyListeners();
    _save();
  }

  /// Для награды за рекламу и покупок.
  void addCoins(int amount) {
    coins += amount;
    notifyListeners();
    _save();
  }

  void rename(String newName) {
    name = newName.trim().isEmpty ? name : newName.trim();
    notifyListeners();
    _save();
  }
}
