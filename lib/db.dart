// lib/db.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class AppDatabase {
  AppDatabase._internal();
  static final AppDatabase instance = AppDatabase._internal();

  static const _dbName = 'board_game_catalog.db';

  // ⬇️ สำคัญ: เพิ่มเวอร์ชัน เมื่อมีการเปลี่ยน schema
  static const _dbVersion = 2; // เดิม 1 → เปลี่ยนเป็น 2

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);
    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE board_games (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        min_players INTEGER NOT NULL,
        max_players INTEGER NOT NULL,
        category TEXT NOT NULL,
        rating REAL NOT NULL,
        play_time_minutes INTEGER NOT NULL,
        note TEXT               -- ✅ คอลัมน์ใหม่ คำแนะนำเกม (nullable)
      );
    ''');

    // seed (จะใส่หรือไม่ใส่ก็ได้)
    await db.insert('board_games', {
      'title': 'Catan',
      'min_players': 3,
      'max_players': 4,
      'category': 'Strategy',
      'rating': 8.2,
      'play_time_minutes': 60,
      'note': 'เหมาะกับ 3–4 คน ฝึกวางแผนแลกเปลี่ยนทรัพยากร',
    });
    await db.insert('board_games', {
      'title': 'Dixit',
      'min_players': 3,
      'max_players': 6,
      'category': 'Party',
      'rating': 7.5,
      'play_time_minutes': 30,
      'note': 'เล่าเรื่องจากภาพ ให้เพื่อนเดาคีย์เวิร์ด',
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // ✅ เพิ่มคอลัมน์ใหม่แบบไม่ลบข้อมูลเดิม
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE board_games ADD COLUMN note TEXT;');
    }
  }
}
