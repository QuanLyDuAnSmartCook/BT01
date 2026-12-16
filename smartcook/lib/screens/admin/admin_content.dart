import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/responsive.dart';
import '../../core/theme.dart';
import '../../data/mappers.dart' show absUrl;
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';

/// Quản trị nội dung: công thức, video, danh mục (thêm / sửa / xóa).
class AdminContent extends StatefulWidget {
  const AdminContent({super.key});
  @override
  State<AdminContent> createState() => _AdminContentState();
}

class _AdminContentState extends State<AdminContent> {
  int _tab = 0;
  String _q = '';

  Future<bool> _confirm(String title, String msg) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(title, style: hd(20)),
        content: Text(msg, style: tx(14)),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('Hủy')),
          ElevatedButton(style: ElevatedButton.styleFrom(minimumSize: const Size(90, 44)), onPressed: () => Navigator.of(c).pop(true), child: const Text('Xóa')),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _openForm([Recipe? r]) async {
    // Cần tải đủ các bước/mẹo trước khi sửa, tránh ghi đè mất dữ liệu.
    if (r != null) await app.openRecipe(r.id, countView: false);
    if (!mounted) return;
    final fresh = r == null ? null : app.recipeById(r.id);
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => RecipeFormScreen(recipe: fresh ?? r)));
  }

  Future<void> _delete(Recipe r) async {
    if (await _confirm('Xóa công thức?', 'Công thức "${r.name}" sẽ bị xóa khỏi hệ thống, danh sách yêu thích và thực đơn.')) {
      app.deleteRecipe(r.id);
      if (mounted) toast(context, 'Đã xóa "${r.name}"');
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return ListView(padding: EdgeInsets.all(wide ? 28 : 16), children: [
      Row(children: [
        Expanded(
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(selectedBackgroundColor: AppColors.primary, selectedForegroundColor: Colors.white, backgroundColor: Colors.white, foregroundColor: AppColors.ink),
            segments: const [
              ButtonSegment(value: 0, label: Text('Công thức')),
              ButtonSegment(value: 1, label: Text('Video')),
              ButtonSegment(value: 2, label: Text('Danh mục')),
            ],
            selected: {_tab},
            onSelectionChanged: (s) => setState(() => _tab = s.first),
          ),
        ),
        if (wide && _tab != 1) ...[
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: _tab == 0 ? () => _openForm() : () => _categoryDialog(),
            icon: const Icon(Icons.add_rounded),
            label: Text(_tab == 0 ? 'Thêm công thức' : 'Thêm danh mục'),
          ),
        ],
      ]),
      if (!wide && _tab != 1) ...[
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _tab == 0 ? () => _openForm() : () => _categoryDialog(),
          icon: const Icon(Icons.add_rounded),
          label: Text(_tab == 0 ? 'Thêm công thức' : 'Thêm danh mục'),
        ),
      ],
      const SizedBox(height: 16),
      if (_tab == 0) _recipes(wide),
      if (_tab == 1) _videos(wide),
      if (_tab == 2) _categories(),
    ]);
  }

  // ---------- Công thức ----------
  Widget _recipes(bool wide) {
    final q = fold(_q);
    final list = app.recipes.where((r) => q.isEmpty || fold(r.name).contains(q)).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      TextField(onChanged: (v) => setState(() => _q = v), decoration: const InputDecoration(hintText: 'Tìm công thức theo tên…', prefixIcon: Icon(Icons.search_rounded))),
      const SizedBox(height: 14),
      if (list.isEmpty)
        const SizedBox(height: 260, child: EmptyState(emoji: '📭', title: 'Không có công thức', message: 'Hãy thêm công thức mới hoặc đổi từ khóa tìm kiếm.'))
      else if (wide)
        _tableWrap(DataTable(
          headingTextStyle: tx(12.5, w: FontWeight.w700, color: AppColors.muted),
          dataRowMinHeight: 64,
          dataRowMaxHeight: 64,
          columns: const [
            DataColumn(label: Text('MÓN ĂN')),
            DataColumn(label: Text('DANH MỤC')),
            DataColumn(label: Text('ĐỘ KHÓ')),
            DataColumn(label: Text('THỜI GIAN')),
            DataColumn(label: Text('LƯỢT XEM'), numeric: true),
            DataColumn(label: Text('VIDEO')),
            DataColumn(label: Text('THAO TÁC')),
          ],
          rows: [
            for (final r in list)
              DataRow(cells: [
                DataCell(Row(children: [
                  FoodImage(imageUrl: r.imageUrl, emoji: r.emoji, colors: r.colors, width: 42, height: 42, radius: 12, size: 20),
                  const SizedBox(width: 12),
                  Text(r.name, style: tx(14, w: FontWeight.w700)),
                ])),
                DataCell(Text(app.categoryById(r.categoryId)?.name ?? '—', style: tx(13.5))),
                DataCell(Pill(r.difficulty.label, bg: r.difficulty.color.withOpacity(0.14), fg: r.difficulty.color)),
                DataCell(Text('${r.minutes} phút', style: tx(13.5))),
                DataCell(Text(fmtNum(r.views), style: tx(13.5))),
                DataCell(r.videoUrl.isEmpty ? Text('—', style: tx(13.5, color: AppColors.muted)) : const Icon(Icons.check_circle_rounded, color: AppColors.green, size: 20)),
                DataCell(Row(children: [
                  IconButton(tooltip: 'Sửa', onPressed: () => _openForm(r), icon: const Icon(Icons.edit_outlined, size: 20)),
                  IconButton(tooltip: 'Xóa', onPressed: () => _delete(r), icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent)),
                ])),
              ]),
          ],
        ))
      else
        for (final r in list)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.line)),
            child: Row(children: [
              FoodImage(imageUrl: r.imageUrl, emoji: r.emoji, colors: r.colors, width: 54, height: 54, radius: 16, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.name, style: tx(14.5, w: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text('${app.categoryById(r.categoryId)?.name ?? '—'} · ${r.difficulty.label} · ${fmtNum(r.views)} lượt xem', style: tx(12, color: AppColors.muted)),
                ]),
              ),
              PopupMenuButton<String>(
                color: Colors.white,
                onSelected: (v) => v == 'e' ? _openForm(r) : _delete(r),
                itemBuilder: (_) => const [PopupMenuItem(value: 'e', child: Text('Sửa')), PopupMenuItem(value: 'd', child: Text('Xóa'))],
              ),
            ]),
          ),
    ]);
  }

  Widget _tableWrap(Widget table) => Container(
        width: double.infinity,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line)),
        child: ClipRRect(borderRadius: BorderRadius.circular(22), child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: ConstrainedBox(constraints: const BoxConstraints(minWidth: 860), child: table))),
      );

  // ---------- Video ----------
  Widget _videos(bool wide) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.amberSoft, borderRadius: BorderRadius.circular(16)),
        child: Text('Chỉ sử dụng video tự quay hoặc từ nguồn được phép. Hãy ghi rõ nguồn và điều kiện sử dụng để kiểm tra khi nghiệm thu.', style: tx(12.5, height: 1.5)),
      ),
      const SizedBox(height: 14),
      for (final r in app.recipes)
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.line)),
          child: Row(children: [
            FoodImage(imageUrl: r.imageUrl, emoji: r.emoji, colors: r.colors, width: 50, height: 50, radius: 14, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.name, style: tx(14.5, w: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(r.videoUrl.isEmpty ? 'Chưa có video' : r.videoUrl, maxLines: 1, overflow: TextOverflow.ellipsis, style: tx(12, color: AppColors.muted)),
                if (r.source.isNotEmpty) Text('Nguồn: ${r.source}', maxLines: 1, overflow: TextOverflow.ellipsis, style: tx(11.5, color: AppColors.muted)),
              ]),
            ),
            const SizedBox(width: 8),
            if (wide) Pill(r.videoUrl.isEmpty ? 'Chưa có' : 'Đã có video', bg: r.videoUrl.isEmpty ? AppColors.line : AppColors.greenSoft, fg: r.videoUrl.isEmpty ? AppColors.muted : AppColors.green),
            IconButton(tooltip: 'Cập nhật video', onPressed: () => _videoDialog(r), icon: const Icon(Icons.video_settings_rounded, color: AppColors.primary)),
          ]),
        ),
    ]);
  }

  void _videoDialog(Recipe r) {
    final url = TextEditingController(text: r.videoUrl);
    final src = TextEditingController(text: r.source);
    String? err;
    showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setD) => AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text('Video: ${r.name}', style: hd(19)),
          content: SizedBox(
            width: 460,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: url, decoration: InputDecoration(labelText: 'Đường dẫn video (https://…)', errorText: err)),
              const SizedBox(height: 12),
              TextField(controller: src, decoration: const InputDecoration(labelText: 'Nguồn & quyền sử dụng')),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(c).pop(), child: const Text('Hủy')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(90, 44)),
              onPressed: () async {
                final v = url.text.trim();
                if (v.isNotEmpty && !v.startsWith('http')) {
                  setD(() => err = 'Đường dẫn phải bắt đầu bằng http hoặc https');
                  return;
                }
                Navigator.of(c).pop();
                // Tải đủ bước/mẹo trước khi lưu để không ghi đè mất dữ liệu.
                await app.openRecipe(r.id, countView: false);
                final cur = app.recipeById(r.id) ?? r;
                cur.videoUrl = v;
                cur.videoSeconds = v.isEmpty ? 0 : cur.videoSeconds;
                cur.source = src.text.trim();
                final e = await app.saveRecipe(cur);
                if (mounted) toast(context, e ?? 'Đã lưu video hướng dẫn');
              },
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Danh mục ----------
  Widget _categories() {
    return Column(children: [
      for (final c in app.categories)
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.line)),
          child: Row(children: [
            Container(width: 48, height: 48, alignment: Alignment.center, decoration: BoxDecoration(color: c.color, borderRadius: BorderRadius.circular(14)), child: Text(c.emoji, style: const TextStyle(fontSize: 24))),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.name, style: tx(15, w: FontWeight.w700)),
                Text('${app.recipes.where((r) => r.categoryId == c.id).length} công thức', style: tx(12, color: AppColors.muted)),
              ]),
            ),
            IconButton(tooltip: 'Sửa', onPressed: () => _categoryDialog(c), icon: const Icon(Icons.edit_outlined, size: 20)),
            IconButton(
              tooltip: 'Xóa',
              icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent),
              onPressed: () async {
                if (app.recipes.any((r) => r.categoryId == c.id)) {
                  toast(context, 'Không thể xóa: danh mục đang có công thức.');
                  return;
                }
                if (await _confirm('Xóa danh mục?', 'Danh mục "${c.name}" sẽ bị xóa.')) app.deleteCategory(c);
              },
            ),
          ]),
        ),
    ]);
  }

  void _categoryDialog([Category? c]) {
    final name = TextEditingController(text: c?.name ?? '');
    final emoji = TextEditingController(text: c?.emoji ?? '🍽️');
    showDialog(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(c == null ? 'Thêm danh mục' : 'Sửa danh mục', style: hd(19)),
        content: SizedBox(
          width: 420,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Tên danh mục')),
            const SizedBox(height: 12),
            TextField(controller: emoji, decoration: const InputDecoration(labelText: 'Biểu tượng (emoji)')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(d).pop(), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 44)),
            onPressed: () {
              if (name.text.trim().isEmpty) return;
              final e = emoji.text.trim().isEmpty ? '🍽️' : emoji.text.trim();
              if (c == null) {
                app.addCategory(name.text.trim(), e);
              } else {
                app.renameCategory(c, name.text.trim(), e);
              }
              Navigator.of(d).pop();
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }
}

// ======================================================================
// Form thêm / sửa công thức
// ======================================================================
class RecipeFormScreen extends StatefulWidget {
  final Recipe? recipe;
  const RecipeFormScreen({super.key, this.recipe});
  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  final _form = GlobalKey<FormState>();
  late final Recipe? r = widget.recipe;
  late final _name = TextEditingController(text: r?.name ?? '');
  late final _desc = TextEditingController(text: r?.description ?? '');
  late final _min = TextEditingController(text: '${r?.minutes ?? 30}');
  late final _srv = TextEditingController(text: '${r?.servings ?? 2}');
  late final _video = TextEditingController(text: r?.videoUrl ?? '');
  late final _source = TextEditingController(text: r?.source ?? '');
  late final _emoji = TextEditingController(text: r?.emoji ?? '🍽️');
  late final _ings = TextEditingController(text: r == null ? '' : r!.ingredients.map((e) => '${e.name} | ${e.qty}').join('\n'));
  late final _steps = TextEditingController(
      text: r == null ? '' : r!.steps.map((e) => '${e.title} | ${e.text} | ${e.minutes}${e.imageUrl.isEmpty ? '' : ' | ${e.imageUrl}'}').join('\n'));
  late final _tips = TextEditingController(text: r == null ? '' : r!.tips.join('\n'));
  late String _imageUrl = r?.imageUrl ?? '';
  late String _imageCredit = r?.imageCredit ?? '';
  bool _imgBusy = false;
  late String _cat = r?.categoryId ?? app.categories.first.id;
  late Difficulty _diff = r?.difficulty ?? Difficulty.easy;

  @override
  void dispose() {
    for (final c in [_name, _desc, _min, _srv, _video, _source, _emoji, _ings, _steps, _tips]) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> _lines(TextEditingController c) => c.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final ings = <RIng>[];
    for (final l in _lines(_ings)) {
      final p = l.split('|');
      final n = p.first.trim();
      ings.add(RIng(MockData.keyFor(n), n, p.length > 1 ? p.sublist(1).join('|').trim() : ''));
    }
    final steps = <CookStep>[];
    for (final l in _lines(_steps)) {
      final p = l.split('|').map((e) => e.trim()).toList();
      final prev = (r != null && steps.length < r!.steps.length) ? r!.steps[steps.length] : null;
      final em = prev?.emoji ?? '👩‍🍳';
      final title = p.length > 1 ? p[0] : 'Bước ${steps.length + 1}';
      final text = p.length > 1 ? p[1] : l;
      final mins = p.length > 2 ? (int.tryParse(p[2]) ?? 0) : (prev?.minutes ?? 0);
      final img = p.length > 3 ? p[3] : (prev?.imageUrl ?? '');
      steps.add(CookStep(title, text, em, mins, img));
    }
    final old = r;
    final colors = old?.colors ?? [MockData.warm, MockData.green, MockData.yellow, MockData.teal, MockData.pink][app.recipes.length % 5];
    final v = _video.text.trim();
    final nr = Recipe(
      id: old?.id ?? 'r${DateTime.now().millisecondsSinceEpoch}',
      name: _name.text.trim(),
      categoryId: _cat,
      emoji: _emoji.text.trim().isEmpty ? '🍽️' : _emoji.text.trim(),
      colors: colors,
      description: _desc.text.trim(),
      minutes: int.tryParse(_min.text) ?? 30,
      servings: int.tryParse(_srv.text) ?? 2,
      difficulty: _diff,
      rating: old?.rating ?? 0,
      ratingCount: old?.ratingCount ?? 0,
      views: old?.views ?? 0,
      isNew: old == null,
      ingredients: ings,
      steps: steps,
      tips: _lines(_tips),
      videoUrl: v,
      videoSeconds: v.isEmpty ? 0 : (old?.videoSeconds ?? 180),
      source: _source.text.trim(),
      imageUrl: _imageUrl,
      imageCredit: _imageUrl == (old?.imageUrl ?? '') ? _imageCredit : '',
    );
    final m = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final err = await app.saveRecipe(nr);
    if (err != null) {
      m.showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    nav.pop();
    m.showSnackBar(SnackBar(content: Text(old == null ? 'Đã thêm công thức và gửi thông báo nội dung mới' : 'Đã cập nhật công thức')));
  }


  Future<void> _pickImage() async {
    try {
      final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 88);
      if (f == null) return;
      setState(() => _imgBusy = true);
      final bytes = await f.readAsBytes();
      final (path, err) = await app.uploadImage(bytes, f.name.isEmpty ? 'recipe.jpg' : f.name);
      if (!mounted) return;
      setState(() => _imgBusy = false);
      if (err != null || path == null) {
        toast(context, err ?? 'Tải ảnh thất bại.');
        return;
      }
      setState(() {
        _imageUrl = absUrl(path);
        _imageCredit = '';
      });
    } catch (e) {
      if (mounted) {
        setState(() => _imgBusy = false);
        toast(context, 'Không chọn được ảnh: $e');
      }
    }
  }

  Future<void> _autoImage() async {
    final cur = r;
    if (cur == null) {
      toast(context, 'Hãy lưu công thức trước, sau đó bấm "Tự tìm ảnh".');
      return;
    }
    setState(() => _imgBusy = true);
    final err = await app.autoImage(cur);
    if (!mounted) return;
    setState(() {
      _imgBusy = false;
      if (err == null) {
        _imageUrl = cur.imageUrl;
        _imageCredit = cur.imageCredit;
      }
    });
    if (err != null) toast(context, err);
  }

  Widget _imageBox() => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.line, width: 1.5)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FoodImage(imageUrl: _imageUrl, emoji: _emoji.text.isEmpty ? '🍽️' : _emoji.text, colors: r?.colors ?? MockData.warm, height: 170, radius: 14, size: 56),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(64, 42)),
              onPressed: _imgBusy ? null : _pickImage,
              icon: _imgBusy ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.cloud_upload_outlined, size: 20),
              label: const Text('Tải ảnh lên (JPG/PNG/WEBP, tối đa 5MB)'),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(64, 42)),
              onPressed: _imgBusy ? null : _autoImage,
              icon: const Icon(Icons.image_search_rounded, size: 20),
              label: const Text('Tự tìm ảnh thật'),
            ),
            if (_imageUrl.isNotEmpty)
              TextButton.icon(onPressed: () => setState(() { _imageUrl = ''; _imageCredit = ''; }), icon: const Icon(Icons.delete_outline_rounded, size: 18), label: const Text('Bỏ ảnh')),
          ]),
          if (_imageCredit.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_imageCredit, style: tx(11.5, color: AppColors.muted))),
        ]),
      );

  Widget _label(String t) => Padding(padding: const EdgeInsets.only(top: 20, bottom: 8), child: Text(t, style: tx(13.5, w: FontWeight.w700, color: AppColors.muted)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(r == null ? 'Thêm công thức' : 'Sửa công thức'), actions: [Padding(padding: const EdgeInsets.only(right: 16), child: ElevatedButton(style: ElevatedButton.styleFrom(minimumSize: const Size(88, 44)), onPressed: _save, child: const Text('Lưu')))]),
      body: MaxW(
        w: 780,
        child: Form(
          key: _form,
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 40), children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 92, child: TextFormField(controller: _emoji, textAlign: TextAlign.center, style: const TextStyle(fontSize: 28), decoration: const InputDecoration(labelText: 'Biểu tượng'))),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Tên món ăn *'), validator: (v) => (v ?? '').trim().isEmpty ? 'Vui lòng nhập tên món' : null)),
            ]),
            const SizedBox(height: 14),
            _imageBox(),
            _label('Danh mục'),
            Wrap(spacing: 8, runSpacing: 8, children: [for (final c in app.categories) FilterPill(label: c.name, emoji: c.emoji, selected: _cat == c.id, onTap: () => setState(() => _cat = c.id))]),
            _label('Độ khó'),
            Wrap(spacing: 8, children: [for (final d in Difficulty.values) FilterPill(label: d.label, selected: _diff == d, onTap: () => setState(() => _diff = d))]),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(child: TextFormField(controller: _min, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Thời gian (phút)'), validator: (v) => int.tryParse(v ?? '') == null ? 'Nhập số' : null)),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(controller: _srv, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Khẩu phần (người)'), validator: (v) => int.tryParse(v ?? '') == null ? 'Nhập số' : null)),
            ]),
            const SizedBox(height: 14),
            TextFormField(controller: _desc, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: 'Mô tả ngắn')),
            _label('Nguyên liệu & định lượng (mỗi dòng: Tên | Định lượng)'),
            TextFormField(controller: _ings, minLines: 5, maxLines: 10, decoration: const InputDecoration(hintText: 'Cà chua | 2 quả\nTrứng gà | 3 quả'), validator: (v) => (v ?? '').trim().isEmpty ? 'Cần ít nhất 1 nguyên liệu' : null),
            _label('Các bước chế biến (mỗi dòng: Tiêu đề | Nội dung chi tiết | Số phút | Link ảnh – hai mục cuối có thể bỏ trống)'),
            TextFormField(controller: _steps, minLines: 5, maxLines: 12, decoration: const InputDecoration(hintText: 'Sơ chế | Rửa sạch và cắt nhỏ nguyên liệu.'), validator: (v) => (v ?? '').trim().isEmpty ? 'Cần ít nhất 1 bước' : null),
            _label('Lưu ý khi nấu (mỗi dòng một lưu ý)'),
            TextFormField(controller: _tips, minLines: 2, maxLines: 6, decoration: const InputDecoration(hintText: 'Chọn cà chua chín đỏ để sốt có màu đẹp.')),
            _label('Video hướng dẫn'),
            TextFormField(controller: _video, decoration: const InputDecoration(labelText: 'Đường dẫn video (https://…)'), validator: (v) => (v ?? '').trim().isNotEmpty && !(v!.trim().startsWith('http')) ? 'Đường dẫn phải bắt đầu bằng http hoặc https' : null),
            const SizedBox(height: 12),
            TextFormField(controller: _source, decoration: const InputDecoration(labelText: 'Nguồn tư liệu & quyền sử dụng')),
          ]),
        ),
      ),
    );
  }
}
