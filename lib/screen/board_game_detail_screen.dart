import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/board_game_provider.dart';
import 'board_game_edit_screen.dart';

class BoardGameDetailScreen extends StatelessWidget {
  const BoardGameDetailScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BoardGameProvider>();
    final bg = provider.findById(id);

    if (bg == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('รายละเอียด')),
        body: const Center(child: Text('ไม่พบรายการนี้')),
      );
    }

    final cs = Theme.of(context).colorScheme;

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
            title: Text(
              bg.title,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // ช่องรายละเอียด
          _ColoredSectionCard(
            title: 'รายละเอียด',
            borderColor: cs.primaryContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TextRow(label: 'ประเภท', value: bg.category),
                const Divider(height: 1),
                _TextRow(
                  label: 'ผู้เล่น',
                  value: '${bg.minPlayers}-${bg.maxPlayers} คน',
                ),
                const Divider(height: 1),
                _TextRow(
                  label: 'เวลาเล่น',
                  value: '${bg.playTimeMinutes} นาที',
                ),
                const Divider(height: 1),
                _TextRow(label: 'เรตติ้ง', value: bg.rating.toStringAsFixed(1)),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ช่องคำแนะนำ
          _ColoredSectionCard(
            title: 'คำแนะนำเกม',
            borderColor: cs.tertiaryContainer,
            child: Text(
              (bg.note ?? '').isNotEmpty ? bg.note! : '—',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),

      // ปุ่มแก้ไขด้านล่าง
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BoardGameEditScreen(id: bg.id),
                  ),
                );
              },
              child: const Text('แก้ไข'),
            ),
          ),
        ),
      ),
    );
  }
}

/// การ์ดแบบมีกรอบสี
class _ColoredSectionCard extends StatelessWidget {
  const _ColoredSectionCard({
    required this.title,
    required this.child,
    required this.borderColor,
  });

  final String title;
  final Widget child;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surface, // สีพื้นของการ์ด
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor.withOpacity(0.9), // สีกรอบพาสเทล
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

/// แถวข้อความซ้าย-ขวา (ไม่มีไอคอน)
class _TextRow extends StatelessWidget {
  const _TextRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
