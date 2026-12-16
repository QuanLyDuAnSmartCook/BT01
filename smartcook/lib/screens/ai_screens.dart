import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/env.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../data/api_client.dart';
import '../data/mock_data.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'navigation.dart';

class Detected {
  String key;
  double conf; // 0..1, 1.0 = nhập tay
  bool manual;
  Detected(this.key, this.conf, {this.manual = false});
}

// ======================================================================
// 1) Chụp / tải ảnh nguyên liệu
// ======================================================================
class AIScanScreen extends StatefulWidget {
  const AIScanScreen({super.key});
  @override
  State<AIScanScreen> createState() => _AIScanScreenState();
}

class _AIScanScreenState extends State<AIScanScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _line =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat(reverse: true);
  bool _busy = false;

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  /// Nhận diện nguyên liệu. [source] != null: chụp/chọn ảnh thật rồi gửi lên backend AI.
  /// Không có [source] (chế độ dữ liệu mẫu): dùng kết quả giả lập.
  Future<void> _analyze([ImageSource? source]) async {
    if (_busy) return;
    if (!Env.useBackend || source == null) {
      setState(() => _busy = true);
      await Future.delayed(const Duration(milliseconds: 1900));
      if (!mounted) return;
      final rnd = Random();
      final pool = [...MockData.supported]..shuffle(rnd);
      final items = pool.take(3 + rnd.nextInt(3)).map((i) => Detected(i.key, 0.62 + rnd.nextDouble() * 0.36)).toList();
      setState(() => _busy = false);
      push(context, IngredientConfirmScreen(initial: items));
      return;
    }
    try {
      final file = await ImagePicker().pickImage(source: source, maxWidth: 1280, imageQuality: 80);
      if (file == null) return; // người dùng hủy
      if (!mounted) return;
      setState(() => _busy = true);
      final res = await api.recognize(await file.readAsBytes());
      if (!mounted) return;
      app.lastRecognitionId = res['recognitionId'] as String?;
      final items = <Detected>[];
      for (final raw in ((res['items'] as List?) ?? const [])) {
        final e = raw as Map;
        items.add(Detected(e['key'] as String, ((e['confidence'] as num?) ?? 0).toDouble()));
      }
      setState(() => _busy = false);
      if (items.isEmpty) toast(context, 'AI chưa nhận ra nguyên liệu nào. Bạn có thể thêm thủ công ở bước sau.');
      push(context, IngredientConfirmScreen(initial: items));
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      toast(context, e is ApiException ? e.message : 'Không thể mở camera/thư viện ảnh trên thiết bị này.');
    }
  }

  void _upload() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Tải ảnh nguyên liệu lên', style: hd(21)),
            const SizedBox(height: 6),
            Text('Chọn một ảnh mẫu để xem thử luồng nhận diện (chọn ảnh thật từ thiết bị sẽ được tích hợp ở bước kế tiếp).',
                style: tx(13, color: AppColors.muted, height: 1.5)),
            const SizedBox(height: 16),
            Row(children: [
              for (final e in const [('🥚🍅🧅', 'Ảnh mẫu 1'), ('🥕🥔🍗', 'Ảnh mẫu 2'), ('🥬🧄🌶️', 'Ảnh mẫu 3')])
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                      _analyze();
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.line)),
                      child: Column(children: [
                        Text(e.$1, style: const TextStyle(fontSize: 22)),
                        const SizedBox(height: 6),
                        Text(e.$2, style: tx(12, w: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ),
            ]),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Nhận diện nguyên liệu')),
      body: MaxW(
        w: 720,
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 32), children: [
          Text('Đặt nguyên liệu vào khung hình rõ nét, đủ sáng để AI nhận diện chính xác hơn.',
              style: tx(14, color: AppColors.muted, height: 1.5)),
          const SizedBox(height: 14),
          AspectRatio(
            aspectRatio: wide ? 16 / 10 : 4 / 4.6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Stack(fit: StackFit.expand, children: [
                Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF3B2C22), Color(0xFF1A110C)], begin: Alignment.topCenter, end: Alignment.bottomCenter))),
                const Center(child: Opacity(opacity: 0.28, child: Text('🥕🍅\n🥚🧅', textAlign: TextAlign.center, style: TextStyle(fontSize: 76, height: 1.25)))),
                CustomPaint(painter: _FramePainter()),
                AnimatedBuilder(
                  animation: _line,
                  builder: (_, __) => Align(
                    alignment: Alignment(0, -0.72 + 1.44 * _line.value),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 44),
                      height: 3,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Colors.transparent, AppColors.primary, Colors.transparent]),
                        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.7), blurRadius: 14)],
                      ),
                    ),
                  ),
                ),
                if (_busy)
                  Container(
                    color: Colors.black.withOpacity(0.62),
                    alignment: Alignment.center,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const SizedBox(width: 44, height: 44, child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 4)),
                      const SizedBox(height: 16),
                      Text('AI đang phân tích ảnh…', style: tx(15, w: FontWeight.w600, color: Colors.white)),
                    ]),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, children: [
            _round(Icons.photo_library_outlined, 'Tải ảnh lên', _busy ? null : (Env.useBackend ? () => _analyze(ImageSource.gallery) : _upload)),
            const SizedBox(width: 32),
            GestureDetector(
              onTap: _busy ? null : () => _analyze(Env.useBackend ? ImageSource.camera : null),
              child: Container(
                width: 82,
                height: 82,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.primary, width: 3)),
                child: Container(decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle), child: const Icon(Icons.photo_camera_rounded, color: Colors.white, size: 32)),
              ),
            ),
            const SizedBox(width: 32),
            _round(Icons.edit_note_rounded, 'Nhập tay', _busy ? null : () => push(context, const IngredientConfirmScreen(initial: []))),
          ]),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.amberSoft, borderRadius: BorderRadius.circular(16)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.info_outline_rounded, size: 20, color: Color(0xFF9A6A12)),
              const SizedBox(width: 10),
              Expanded(child: Text('Camera không dùng được trên trình duyệt hoặc thiết bị của bạn? Hãy chọn "Tải ảnh lên" hoặc "Nhập tay" nguyên liệu.', style: tx(12.5, height: 1.5))),
            ]),
          ),
          const SizedBox(height: 20),
          Text('Nguyên liệu AI hỗ trợ nhận diện', style: hd(18)),
          const SizedBox(height: 4),
          Text('Phiên bản này chỉ nhận diện nhóm nguyên liệu phổ biến dưới đây.', style: tx(12.5, color: AppColors.muted)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final i in MockData.supported)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.line)),
                child: Text('${i.emoji} ${i.name}', style: tx(12.5, w: FontWeight.w500)),
              ),
          ]),
        ]),
      ),
    );
  }

  Widget _round(IconData i, String label, VoidCallback? onTap) => Column(children: [
        Material(
          color: Colors.white,
          shape: CircleBorder(side: BorderSide(color: AppColors.line, width: 1.5)),
          child: InkWell(customBorder: const CircleBorder(), onTap: onTap, child: Padding(padding: const EdgeInsets.all(16), child: Icon(i, size: 26, color: AppColors.ink))),
        ),
        const SizedBox(height: 6),
        Text(label, style: tx(12, w: FontWeight.w600, color: AppColors.muted)),
      ]);
}

class _FramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const m = 34.0, l = 38.0;
    final r = Rect.fromLTRB(m, m + 10, size.width - m, size.height - m - 10);
    void corner(Offset o, double dx, double dy) {
      canvas.drawLine(o, o + Offset(dx * l, 0), p);
      canvas.drawLine(o, o + Offset(0, dy * l), p);
    }

    corner(r.topLeft, 1, 1);
    corner(r.topRight, -1, 1);
    corner(r.bottomLeft, 1, -1);
    corner(r.bottomRight, -1, -1);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ======================================================================
// 2) Xác nhận / chỉnh sửa kết quả nhận diện
// ======================================================================
Future<String?> pickIngredient(BuildContext context, Set<String> exclude) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _IngPicker(exclude: exclude),
  );
}

class _IngPicker extends StatefulWidget {
  final Set<String> exclude;
  const _IngPicker({required this.exclude});
  @override
  State<_IngPicker> createState() => _IngPickerState();
}

class _IngPickerState extends State<_IngPicker> {
  String _q = '';
  @override
  Widget build(BuildContext context) {
    final list = MockData.supported.where((i) => !widget.exclude.contains(i.key) && fold(i.name).contains(fold(_q))).toList();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(22, 18, 22, 18 + MediaQuery.of(context).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Chọn nguyên liệu', style: hd(21)),
          const SizedBox(height: 12),
          TextField(onChanged: (v) => setState(() => _q = v), decoration: const InputDecoration(hintText: 'Tìm nguyên liệu…', prefixIcon: Icon(Icons.search_rounded))),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: SingleChildScrollView(
              child: list.isEmpty
                  ? Padding(padding: const EdgeInsets.all(20), child: Text('Không có nguyên liệu phù hợp trong danh sách hỗ trợ.', style: tx(13.5, color: AppColors.muted)))
                  : Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final i in list)
                        ActionChip(
                          backgroundColor: AppColors.bg,
                          side: const BorderSide(color: AppColors.line),
                          label: Text('${i.emoji} ${i.name}', style: tx(13.5, w: FontWeight.w600)),
                          onPressed: () => Navigator.of(context).pop(i.key),
                        ),
                    ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class IngredientConfirmScreen extends StatefulWidget {
  final List<Detected> initial;
  const IngredientConfirmScreen({super.key, required this.initial});
  @override
  State<IngredientConfirmScreen> createState() => _IngredientConfirmScreenState();
}

class _IngredientConfirmScreenState extends State<IngredientConfirmScreen> {
  late final List<Detected> _items = [...widget.initial];
  Set<String> get _keys => _items.map((e) => e.key).toSet();

  Future<void> _add() async {
    final k = await pickIngredient(context, _keys);
    if (k != null) setState(() => _items.add(Detected(k, 1, manual: true)));
  }

  Future<void> _replace(Detected d) async {
    final k = await pickIngredient(context, _keys);
    if (k != null) {
      setState(() {
        d.key = k;
        d.conf = 1;
        d.manual = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = widget.initial.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Xác nhận nguyên liệu')),
      body: MaxW(
        w: 720,
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 120), children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.greenSoft, borderRadius: BorderRadius.circular(16)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.fact_check_outlined, size: 20, color: AppColors.green),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                    hasPhoto
                        ? 'Kết quả AI có thể chưa chính xác. Hãy kiểm tra, sửa hoặc thêm/xóa nguyên liệu trước khi nhận gợi ý món.'
                        : 'Hãy thêm các nguyên liệu bạn đang có để nhận gợi ý món phù hợp.',
                    style: tx(13, height: 1.5)),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: Text(hasPhoto ? 'Nguyên liệu nhận diện (${_items.length})' : 'Nguyên liệu của bạn (${_items.length})', style: hd(20))),
            TextButton.icon(onPressed: _add, icon: const Icon(Icons.add_rounded, size: 20), label: const Text('Thêm')),
          ]),
          const SizedBox(height: 8),
          if (_items.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 36),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line)),
              child: Column(children: [
                const Text('🧺', style: TextStyle(fontSize: 42)),
                const SizedBox(height: 8),
                Text('Chưa có nguyên liệu nào', style: tx(14.5, w: FontWeight.w700)),
                const SizedBox(height: 12),
                OutlinedButton.icon(onPressed: _add, icon: const Icon(Icons.add_rounded), label: const Text('Thêm nguyên liệu')),
              ]),
            ),
          for (final d in _items) _tile(d),
        ]),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.line))),
        child: MaxW(
          w: 720,
          child: ElevatedButton.icon(
            onPressed: _items.isEmpty
                ? null
                : () {
                    app.reportConfirmed(_keys);
                    push(context, SuggestionScreen(keys: _keys));
                  },
            icon: const Icon(Icons.auto_awesome_rounded, size: 20),
            label: Text('Gợi ý món ăn (${_items.length} nguyên liệu)'),
          ),
        ),
      ),
    );
  }

  Widget _tile(Detected d) {
    final ing = MockData.ing(d.key)!;
    final pct = (d.conf * 100).round();
    final Color c = d.manual ? AppColors.muted : (d.conf >= 0.85 ? AppColors.green : (d.conf >= 0.7 ? AppColors.amber : AppColors.primary));
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.line)),
      child: Row(children: [
        Container(width: 52, height: 52, alignment: Alignment.center, decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(16)), child: Text(ing.emoji, style: const TextStyle(fontSize: 28))),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(ing.name, style: tx(15.5, w: FontWeight.w700)),
            const SizedBox(height: 6),
            if (d.manual)
              Text('Thêm thủ công', style: tx(12, color: AppColors.muted))
            else ...[
              Row(children: [
                Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: d.conf, minHeight: 6, backgroundColor: AppColors.line, color: c))),
                const SizedBox(width: 10),
                Text('$pct%', style: tx(12.5, w: FontWeight.w700, color: c)),
              ]),
              if (d.conf < 0.7) Padding(padding: const EdgeInsets.only(top: 4), child: Text('Độ tin cậy thấp – hãy kiểm tra lại', style: tx(11.5, color: AppColors.primary))),
            ],
          ]),
        ),
        IconButton(tooltip: 'Sửa', onPressed: () => _replace(d), icon: const Icon(Icons.edit_outlined, size: 20)),
        IconButton(tooltip: 'Xóa', onPressed: () => setState(() => _items.remove(d)), icon: const Icon(Icons.close_rounded, size: 22, color: AppColors.muted)),
      ]),
    );
  }
}

// ======================================================================
// 3) Kết quả gợi ý món ăn (chỉ lấy từ kho công thức)
// ======================================================================
class SuggestionScreen extends StatelessWidget {
  final Set<String> keys;
  const SuggestionScreen({super.key, required this.keys});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Món ăn gợi ý')),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final list = app.suggest(keys);
          return MaxW(
            w: 760,
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 32), children: [
              Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text('Nguyên liệu của bạn:', style: tx(13, color: AppColors.muted)),
                for (final k in keys) Pill('${MockData.ing(k)?.emoji ?? ''} ${MockData.ing(k)?.name ?? k}', bg: AppColors.greenSoft, fg: AppColors.green, fontSize: 12.5),
              ]),
              const SizedBox(height: 16),
              if (list.isEmpty)
                const SizedBox(
                  height: 360,
                  child: EmptyState(emoji: '🍽️', title: 'Chưa có món phù hợp', message: 'Kho công thức hiện chưa có món nào dùng các nguyên liệu này. Hãy thử thêm nguyên liệu khác.'),
                )
              else ...[
                Text('${list.length} món có thể nấu', style: hd(21)),
                const SizedBox(height: 12),
                for (final s in list) _card(context, s),
              ],
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.amberSoft, borderRadius: BorderRadius.circular(16)),
                child: Text('Gợi ý chỉ lấy từ kho công thức SmartCook, dựa trên nguyên liệu bạn đã xác nhận.', style: tx(12.5, height: 1.5)),
              ),
            ]),
          );
        },
      ),
    );
  }

  Widget _card(BuildContext context, Suggestion s) {
    final r = s.recipe;
    final pct = (s.ratio * 100).round();
    final c = pct >= 80 ? AppColors.green : (pct >= 50 ? AppColors.amber : AppColors.primary);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line), boxShadow: softShadow),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => openRecipe(context, r.id),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                FoodImage(imageUrl: r.imageUrl, emoji: r.emoji, colors: r.colors, width: 84, height: 84, radius: 18, size: 40),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.name, style: tx(16, w: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('${r.minutes} phút · ${r.difficulty.label}', style: tx(12.5, color: AppColors.muted)),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: s.ratio, minHeight: 8, backgroundColor: AppColors.line, color: c))),
                      const SizedBox(width: 10),
                      Text('$pct% phù hợp', style: tx(12.5, w: FontWeight.w700, color: c)),
                    ]),
                  ]),
                ),
              ]),
              const SizedBox(height: 12),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final i in s.have) Pill('✓ ${i.name}', bg: AppColors.greenSoft, fg: AppColors.green),
                for (final i in s.missing) Pill('Thiếu: ${i.name}', bg: AppColors.amberSoft, fg: const Color(0xFF9A6A12)),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
