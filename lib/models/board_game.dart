// lib/models/board_game.dart
class BoardGame {
  int? id;
  String title;
  int minPlayers;
  int maxPlayers;
  String category;
  double rating;
  int playTimeMinutes;
  String? note; // ✅ คำแนะนำเกม (nullable)

  BoardGame({
    this.id,
    required this.title,
    required this.minPlayers,
    required this.maxPlayers,
    required this.category,
    required this.rating,
    required this.playTimeMinutes,
    this.note, // ✅
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'min_players': minPlayers,
      'max_players': maxPlayers,
      'category': category,
      'rating': rating,
      'play_time_minutes': playTimeMinutes,
      'note': note, // ✅
    };
  }

  factory BoardGame.fromMap(Map<String, dynamic> map) {
    return BoardGame(
      id: map['id'] as int?,
      title: map['title'] as String,
      minPlayers: map['min_players'] as int,
      maxPlayers: map['max_players'] as int,
      category: map['category'] as String,
      rating: (map['rating'] as num).toDouble(),
      playTimeMinutes: map['play_time_minutes'] as int,
      note: map['note'] as String?, // ✅
    );
  }
}
