import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo_item.dart';
import 'dart:convert';

class TodoProvider with ChangeNotifier {
  List<TodoItem> _items = [];
  static const String _storageKey = 'todo_list';

  List<TodoItem> get items => [..._items];

  TodoProvider() {
    _loadFromPrefs();
  }

  void addItem(String title) {
    final newItem = TodoItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      createdAt: DateTime.now(),
    );
    _items.add(newItem);
    _saveToPrefs();
    notifyListeners();
  }

  void toggleDone(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(isDone: !_items[index].isDone);
      _saveToPrefs();
      notifyListeners();
    }
  }

  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);
    _saveToPrefs();
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = json.encode(
      _items.map((item) => item.toMap()).toList(),
    );
    await prefs.setString(_storageKey, encodedData);
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encodedData = prefs.getString(_storageKey);
    if (encodedData != null) {
      final List<dynamic> decodedData = json.decode(encodedData);
      _items = decodedData.map((item) => TodoItem.fromMap(item)).toList();
      notifyListeners();
    }
  }
}
