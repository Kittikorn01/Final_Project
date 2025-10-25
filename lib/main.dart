import 'package:flutter/material.dart';
import 'package:project_final/providers/board_game_provider.dart';
import 'package:project_final/screen/board_game_list_screen.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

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
        theme: ThemeData(
          textTheme: GoogleFonts.mitrTextTheme(),
          colorSchemeSeed: const Color.fromARGB(255, 211, 144, 244),
          useMaterial3: true,
        ),
        home: const BoardGameListScreen(),
      ),
    );
  }
}
