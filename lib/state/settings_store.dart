import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SortOrder { title, year }

/// Settings saved on the device with shared_preferences.
class SettingsStore extends ChangeNotifier {
  static const _darkKey = 'dark_mode';
  static const _sortKey = 'sort_order';

  bool _darkMode = false;
  SortOrder _sortOrder = SortOrder.title;

  bool get darkMode => _darkMode;
  SortOrder get sortOrder => _sortOrder;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _darkMode = prefs.getBool(_darkKey) ?? false;
      _sortOrder = prefs.getString(_sortKey) == SortOrder.year.name
          ? SortOrder.year
          : SortOrder.title;
    } catch (e) {
      debugPrint('Could not read settings: $e');
    }
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_darkKey, value);
    } catch (e) {
      debugPrint('Could not save the theme: $e');
    }
  }

  Future<void> setSortOrder(SortOrder value) async {
    _sortOrder = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sortKey, value.name);
    } catch (e) {
      debugPrint('Could not save the sort order: $e');
    }
  }
}
