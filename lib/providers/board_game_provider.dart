// lib/board_game_provider.dart
import 'package:flutter/foundation.dart';
import 'package:project_final/db.dart';
import 'package:project_final/models/board_game.dart';

class BoardGameProvider extends ChangeNotifier {
  final List<BoardGame> _items = [];
  bool _initialized = false;
  bool _loading = false;

  List<BoardGame> get items => List.unmodifiable(_items);
  bool get loading => _loading;

  Future<void> initAndLoad() async {
    if (_initialized) return;
    _initialized = true;
    await loadAll();
  }

  Future<void> loadAll() async {
    _loading = true;
    notifyListeners();
    try {
      final db = await AppDatabase.instance.database;
      final rows = await db.query(
        'board_games',
        orderBy: 'title COLLATE NOCASE ASC',
      );
      _items
        ..clear()
        ..addAll(rows.map((e) => BoardGame.fromMap(e)));
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> deleteById(int id) async {
    final db = await AppDatabase.instance.database;
    await db.delete('board_games', where: 'id = ?', whereArgs: [id]);
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // helper (ไว้ใช้ในหน้าอื่น)
  BoardGame? findById(int id) {
    try {
      return _items.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  // (เผื่อในหน้า Add/Edit ต่อไป)
  Future<int> insert(BoardGame bg) async {
    final db = await AppDatabase.instance.database;
    final id = await db.insert('board_games', bg.toMap());
    await loadAll();
    return id;
  }

  Future<int> update(BoardGame bg) async {
    final db = await AppDatabase.instance.database;
    final count = await db.update(
      'board_games',
      bg.toMap(),
      where: 'id = ?',
      whereArgs: [bg.id],
    );
    await loadAll();
    return count;
  }
}
