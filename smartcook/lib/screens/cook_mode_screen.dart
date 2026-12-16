import 'dart:async';
import 'package:flutter/material.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../data/mock_data.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Chế độ nấu: hiển thị từng bước theo thứ tự, kèm ảnh minh họa (không lưu tiến độ học tập).
class CookModeScreen extends StatefulWidget {
  final String id;
  const CookModeScreen({super.key, required this.id});
  @override
  State<CookModeScreen> createState() => _CookModeScreenState();
}

class _CookModeScreenState extends State<CookModeScreen> {
  final _pc = PageController();
  int _i = 0;
  Timer? _timer;
  int _left = 0; // giây còn lại của bộ hẹn giờ

  @override
  void dispose() {
    _timer?.cancel();
    _pc.dispose();
    super.dispose();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    _left = 0;
  }

  void _startTimer(int minutes) {
    _timer?.cancel();
    setState(() => _left = minutes * 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_left <= 1) {
        t.cancel();
        setState(() => _left = 0);
        toast(context, '⏰ Hết giờ! Kiểm tra món của bạn nhé.');
      } else {
        setState(() => _left--);
      }
    });
  }

  String _mmss(int s) => '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  void _go(int to) => _pc.animateToPage(to, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);

  @override
  Widget build(BuildContext context) {
    final r = app.recipeById(widget.id);
    if (r == null) return const Scaffold(body: SizedBox());
    final n = r.steps.length;
    final last = _i == n - 1;
    return Scaffold(
      backgroundColor: AppColors.dark,
      body: SafeArea(
        child: MaxW(
          w: 760,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(children: [
                IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close_rounded, color: Colors.white)),
                Expanded(
                  child: Column(children: [
                    Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: tx(15, w: FontWeight.w700, color: Colors.white)),
                    Text('Bước ${_i + 1} / $n', style: tx(12.5, color: Colors.white60)),
                  ]),
                ),
                IconButton(tooltip: 'Nguyên liệu', onPressed: () => _ingredients(context, r), icon: const Icon(Icons.list_alt_rounded, color: Colors.white)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
              child: Row(children: [
                for (var k = 0; k < n; k++)
                  Expanded(
                    child: Container(
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(color: k <= _i ? AppColors.primary : Colors.white24, borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
              ]),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pc,
                itemCount: n,
                onPageChanged: (v) => setState(() {
                  _i = v;
                  _stopTimer();
                }),
                itemBuilder: (_, k) {
                  final s = r.steps[k];
                  return ListView(padding: const EdgeInsets.fromLTRB(22, 14, 22, 20), children: [
                    if (s.imageUrl.isNotEmpty)
                      FoodImage(imageUrl: s.imageUrl, emoji: s.emoji, colors: r.colors, height: 230, radius: 28, size: 100)
                    else
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: 72,
                          height: 72,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(22)),
                          child: Text(s.emoji, style: const TextStyle(fontSize: 38)),
                        ),
                      ),
                    const SizedBox(height: 18),
                    Text(s.title, style: hd(30, color: Colors.white)),
                    const SizedBox(height: 14),
                    Text(s.text, style: tx(18, color: Colors.white.withOpacity(0.9), height: 1.7)),
                    if (k == 0 && s.title.startsWith('Chuẩn bị')) ...[
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(18)),
                        child: Column(children: [
                          for (final i in r.ingredients)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Row(children: [
                                const Icon(Icons.check_circle_outline_rounded, size: 18, color: Colors.white54),
                                const SizedBox(width: 10),
                                Expanded(child: Text(i.name, style: tx(15, color: Colors.white))),
                                Text(i.qty, style: tx(14, w: FontWeight.w700, color: const Color(0xFFFFB98A))),
                              ]),
                            ),
                        ]),
                      ),
                    ],
                    if (s.minutes > 0) ...[
                      const SizedBox(height: 20),
                      Row(children: [
                        Pill('${s.minutes} phút', icon: Icons.timer_outlined, bg: Colors.white12, fg: Colors.white),
                        const SizedBox(width: 12),
                        if (_left > 0) ...[
                          Text(_mmss(_left), style: hd(26, color: const Color(0xFFFFB98A))),
                          IconButton(onPressed: () => setState(_stopTimer), icon: const Icon(Icons.stop_circle_outlined, color: Colors.white70)),
                        ] else
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white30), minimumSize: const Size(64, 40)),
                            onPressed: () => _startTimer(s.minutes),
                            icon: const Icon(Icons.alarm_add_rounded, size: 18),
                            label: const Text('Hẹn giờ'),
                          ),
                      ]),
                    ],
                  ]);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white30)),
                    onPressed: _i == 0 ? null : () => _go(_i - 1),
                    icon: const Icon(Icons.arrow_back_rounded, size: 20),
                    label: const Text('Bước trước'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (last) {
                        final m = ScaffoldMessenger.of(context);
                        Navigator.of(context).pop();
                        m.showSnackBar(const SnackBar(content: Text('Chúc bạn ngon miệng! 🎉')));
                      } else {
                        _go(_i + 1);
                      }
                    },
                    icon: Icon(last ? Icons.check_rounded : Icons.arrow_forward_rounded, size: 20),
                    label: Text(last ? 'Hoàn tất món ăn' : 'Bước tiếp theo'),
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  void _ingredients(BuildContext context, Recipe r) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        builder: (_, sc) => ListView(controller: sc, padding: const EdgeInsets.fromLTRB(22, 18, 22, 28), children: [
          Text('Nguyên liệu cần chuẩn bị', style: hd(22)),
          const SizedBox(height: 14),
          for (final i in r.ingredients)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                Text(MockData.ing(i.key)?.emoji ?? '🧂', style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(child: Text(i.name, style: tx(15, w: FontWeight.w600))),
                Text(i.qty, style: tx(14.5, w: FontWeight.w700, color: AppColors.primary)),
              ]),
            ),
        ]),
      ),
    );
  }
}
