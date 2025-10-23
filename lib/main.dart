// lib/main.dart
import 'package:flutter/material.dart';
import 'package:project_final/providers/board_game_provider.dart';
import 'package:project_final/screen/board_game_list_screen.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BoardGameApp());
}

class BoardGameApp extends StatelessWidget {
  const BoardGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BoardGameProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Board Game Catalog',
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const BoardGameListScreen(),
      ),
    );
  }
}
