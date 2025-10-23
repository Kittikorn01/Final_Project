// lib/board_game_list_screen.dart
import 'package:flutter/material.dart';
import 'package:project_final/providers/board_game_provider.dart';
import 'package:project_final/screen/board_game_detail_screen.dart';
import 'package:project_final/screen/board_game_edit_screen.dart';
import 'package:provider/provider.dart';

class BoardGameListScreen extends StatefulWidget {
  const BoardGameListScreen({super.key});

  @override
  State<BoardGameListScreen> createState() => _BoardGameListScreenState();
}

class _BoardGameListScreenState extends State<BoardGameListScreen> {
  @override
  void initState() {
    super.initState();
    // โหลดข้อมูลครั้งแรก
    Future.microtask(() => context.read<BoardGameProvider>().initAndLoad());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BoardGameProvider>();
    final items = provider.items;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FF),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFFFD6E8), // ชมพู
                Color(0xFFC7D9FF), // ฟ้า
              ],
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
            elevation: 0,
            title: const Text(
              'Board Games',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),

      body: Builder(
        builder: (context) {
          if (provider.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (items.isEmpty) {
            return _EmptyState(
              onAdd: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BoardGameEditScreen(),
                  ),
                );
              },
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final bg = items[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 2,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BoardGameDetailScreen(id: bg.id!),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        // ด้านซ้าย: ครอบไอคอนด้วย Center หรือ Align
                        SizedBox(
                          height: 64, // ความสูงเท่ากับการ์ดโดยประมาณ
                          child: Center(
                            child: Icon(
                              Icons.casino_rounded,
                              size: 32,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // ด้านขวา: ข้อมูล
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bg.title,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${bg.category} • ${bg.minPlayers}-${bg.maxPlayers} players • ${bg.playTimeMinutes} min',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: Colors.grey[700]),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    color: Colors.amber,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    bg.rating.toStringAsFixed(1),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // ปุ่มลบเล็ก ๆ มุมขวา
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          color: Colors.grey[600],
                          onPressed: () => _confirmDelete(
                            context,
                            bg,
                          ), // 👈 เรียกฟังก์ชันด้านล่าง
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BoardGameEditScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Game'),
        elevation: 4,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, bg) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ลบรายการ'),
        content: Text('ต้องการลบ “${bg.title}” ใช่ไหม?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await context.read<BoardGameProvider>().deleteById(bg.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('ลบ “${bg.title}” แล้ว')));
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            const Text(
              'ยังไม่มีบอร์ดเกม',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            const Text('กดปุ่ม “Add Game” เพื่อสร้างรายการแรกของคุณ'),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
