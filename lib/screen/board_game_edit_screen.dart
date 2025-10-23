// lib/screens/board_game_edit_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/board_game.dart';
import '../providers/board_game_provider.dart';

class BoardGameEditScreen extends StatefulWidget {
  const BoardGameEditScreen({super.key, this.id});
  final int? id; // null = add, not null = edit

  @override
  State<BoardGameEditScreen> createState() => _BoardGameEditScreenState();
}

class _BoardGameEditScreenState extends State<BoardGameEditScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleCtrl = TextEditingController();
  final _minCtrl = TextEditingController();
  final _maxCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _ratingCtrl = TextEditingController();
  final _playTimeCtrl = TextEditingController();
  final _noteCtrl = TextEditingController(); // ✅ กล่องคำแนะนำ

  bool _loadedInitial = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _minCtrl.dispose();
    _maxCtrl.dispose();
    _categoryCtrl.dispose();
    _ratingCtrl.dispose();
    _playTimeCtrl.dispose();
    _noteCtrl.dispose(); // ✅
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BoardGameProvider>();
    final isEdit = widget.id != null;

    // โหลดค่าเดิมใส่ฟอร์มตอนเข้าโหมดแก้ไข
    if (isEdit && !_loadedInitial) {
      final bg = provider.findById(widget.id!);
      if (bg != null) {
        _titleCtrl.text = bg.title;
        _minCtrl.text = bg.minPlayers.toString();
        _maxCtrl.text = bg.maxPlayers.toString();
        _categoryCtrl.text = bg.category;
        _ratingCtrl.text = bg.rating.toString();
        _playTimeCtrl.text = bg.playTimeMinutes.toString();
        _noteCtrl.text = bg.note ?? ''; // ✅
      }
      _loadedInitial = true;
    }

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
              isEdit ? 'แก้ไขบอร์ดเกม' : 'เพิ่มบอร์ดเกม',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'ชื่อเกม',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'กรอกชื่อเกม' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _minCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Min players',
                      border: OutlineInputBorder(),
                    ),
                    validator: _intValidator,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _maxCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Max players',
                      border: OutlineInputBorder(),
                    ),
                    validator: _intValidator,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _categoryCtrl,
              decoration: const InputDecoration(
                labelText: 'หมวดหมู่ (เช่น Strategy/Party)',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'กรอกหมวดหมู่' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _ratingCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Rating (0 – 10)',
                      border: OutlineInputBorder(),
                    ),
                    validator: _doubleValidator,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _playTimeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'เวลาเล่น (นาที)',
                      border: OutlineInputBorder(),
                    ),
                    validator: _intValidatorPositive,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ✅ ช่อง "คำแนะนำเกม"
            TextFormField(
              controller: _noteCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'คำแนะนำเกม (ไม่บังคับ)',
                hintText: 'ใส่รายละเอียด/วิธีการเล่น',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => _save(provider),
              label: Text(isEdit ? 'บันทึกการแก้ไข' : 'เพิ่มเกม'),
            ),
          ],
        ),
      ),
    );
  }

  String? _intValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'กรอกตัวเลข';
    final n = int.tryParse(v);
    if (n == null) return 'ตัวเลขไม่ถูกต้อง';
    if (n < 1) return 'ต้องมากกว่าหรือเท่ากับ 1';
    return null;
  }

  String? _intValidatorPositive(String? v) {
    if (v == null || v.trim().isEmpty) return 'กรอกตัวเลข';
    final n = int.tryParse(v);
    if (n == null) return 'ตัวเลขไม่ถูกต้อง';
    if (n <= 0) return 'ต้องมากกว่า 0';
    return null;
  }

  String? _doubleValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'กรอกตัวเลข';
    final d = double.tryParse(v);
    if (d == null) return 'ตัวเลขไม่ถูกต้อง';
    if (d < 0 || d > 10) return 'ช่วง 0–10';
    return null;
  }

  Future<void> _save(BoardGameProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    final minP = int.parse(_minCtrl.text);
    final maxP = int.parse(_maxCtrl.text);
    final playTime = int.parse(_playTimeCtrl.text);
    final rating = double.parse(_ratingCtrl.text);

    if (minP > maxP) {
      _toast('minPlayers ต้อง ≤ maxPlayers');
      return;
    }

    final bg = BoardGame(
      id: widget.id, // null = add, not null = edit
      title: _titleCtrl.text.trim(),
      minPlayers: minP,
      maxPlayers: maxP,
      category: _categoryCtrl.text.trim(),
      rating: rating,
      playTimeMinutes: playTime,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(), // ✅
    );

    if (widget.id == null) {
      await provider.insert(bg);
      if (!mounted) return;
      _toast('เพิ่มเกมแล้ว');
    } else {
      await provider.update(bg);
      if (!mounted) return;
      _toast('บันทึกการแก้ไขแล้ว');
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }
}
