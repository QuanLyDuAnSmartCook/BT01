import 'package:flutter/material.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../data/mock_data.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/recipe_video.dart';
import 'cook_mode_screen.dart';
import 'meal_plan_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  final String id;
  const RecipeDetailScreen({super.key, required this.id});
  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    // Tải các bước, mẹo và bình luận từ backend.
    app.openRecipe(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final r = app.recipeById(widget.id);
        if (r == null) {
          return Scaffold(appBar: AppBar(), body: const EmptyState(emoji: '🍽️', title: 'Món ăn không còn tồn tại', message: 'Công thức này có thể đã bị gỡ bởi quản trị viên.'));
        }
        final cat = app.categoryById(r.categoryId);
        final comments = app.commentsOf(r.id);
        return Scaffold(
          body: CustomScrollView(slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 270,
              backgroundColor: r.accent,
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: Material(
                  color: Colors.white.withOpacity(0.94),
                  shape: const CircleBorder(),
                  child: InkWell(customBorder: const CircleBorder(), onTap: () => Navigator.of(context).pop(), child: const Icon(Icons.arrow_back_rounded)),
                ),
              ),
              actions: [Padding(padding: const EdgeInsets.fromLTRB(0, 8, 14, 8), child: HeartBtn(r.id))],
              flexibleSpace: FlexibleSpaceBar(
                background: SizedBox.expand(child: FoodImage(imageUrl: r.imageUrl, emoji: r.emoji, colors: r.colors, radius: 0, size: 120)),
              ),
            ),
            SliverToBoxAdapter(
              child: MaxW(
                w: 860,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Pill('${cat?.emoji ?? ''} ${cat?.name ?? ''}'),
                      const SizedBox(width: 8),
                      if (r.isNew) const Pill('Mới', bg: AppColors.dark, fg: Colors.white),
                    ]),
                    const SizedBox(height: 12),
                    Text(r.name, style: hd(isWide(context) ? 36 : 28)),
                    const SizedBox(height: 10),
                    Row(children: [
                      StarRating(r.rating, size: 18),
                      const SizedBox(width: 8),
                      Text('${r.rating.toStringAsFixed(1)} (${r.ratingCount} đánh giá)', style: tx(13, color: AppColors.muted)),
                    ]),
                    const SizedBox(height: 14),
                    Text(r.description, style: tx(15, color: const Color(0xFF5A4B40), height: 1.6)),
                    const SizedBox(height: 18),
                    Row(children: [
                      _info(Icons.schedule_rounded, '${r.minutes} phút', 'Thời gian'),
                      _info(Icons.groups_rounded, '${r.servings} người', 'Khẩu phần'),
                      _info(Icons.bar_chart_rounded, r.difficulty.label, 'Độ khó', color: r.difficulty.color),
                    ]),
                    const SizedBox(height: 24),
                    Text('Video hướng dẫn', style: hd(21)),
                    const SizedBox(height: 12),
                    RecipeVideo(key: ValueKey('v-${r.id}-${r.videoUrl}'), recipe: r),
                    const SizedBox(height: 26),
                    _tabs(r, comments.length),
                    const SizedBox(height: 18),
                    if (_tab == 0) _ingredients(r),
                    if (_tab == 1) _steps(r),
                    if (_tab == 2) _Reviews(recipe: r, comments: comments),
                    if (r.imageCredit.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Row(children: [
                        const Icon(Icons.photo_camera_outlined, size: 16, color: AppColors.muted),
                        const SizedBox(width: 6),
                        Expanded(child: Text(r.imageCredit, style: tx(12, color: AppColors.muted))),
                      ]),
                    ],
                    if (r.source.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      Row(children: [
                        const Icon(Icons.verified_outlined, size: 16, color: AppColors.muted),
                        const SizedBox(width: 6),
                        Expanded(child: Text('Nguồn tư liệu: ${r.source}', style: tx(12, color: AppColors.muted))),
                      ]),
                    ],
                  ]),
                ),
              ),
            ),
          ]),
          bottomNavigationBar: Container(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.line))),
            child: MaxW(
              w: 860,
              child: Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => showMealSheet(context, recipeId: r.id),
                    icon: const Icon(Icons.calendar_month_rounded, size: 20),
                    label: const Text('Thêm vào thực đơn'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => CookModeScreen(id: r.id))),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Bắt đầu nấu'),
                  ),
                ),
              ]),
            ),
          ),
        );
      },
    );
  }

  Widget _info(IconData i, String v, String l, {Color color = AppColors.primary}) => Expanded(
        child: Container(
          margin: const EdgeInsets.only(right: 10),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.line)),
          child: Column(children: [
            Icon(i, color: color, size: 24),
            const SizedBox(height: 6),
            Text(v, style: tx(14, w: FontWeight.w700), textAlign: TextAlign.center),
            Text(l, style: tx(11.5, color: AppColors.muted)),
          ]),
        ),
      );

  Widget _tabs(Recipe r, int nComments) {
    final names = ['Nguyên liệu (${r.ingredients.length})', 'Cách làm (${r.steps.length})', 'Đánh giá ($nComments)'];
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: const Color(0xFFF6EBDF), borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        for (var i = 0; i < names.length; i++)
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _tab = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _tab == i ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: _tab == i ? softShadow : null,
                ),
                child: Text(names[i], textAlign: TextAlign.center, style: tx(13, w: _tab == i ? FontWeight.w700 : FontWeight.w500, color: _tab == i ? AppColors.primary : AppColors.muted)),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _ingRow(RIng i) {
    final ing = MockData.ing(i.key);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.line)),
      child: Row(children: [
        Text(ing?.emoji ?? '🧂', style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 12),
        Expanded(child: Text(i.name, style: tx(14.5, w: FontWeight.w600))),
        Text(i.qty, style: tx(14, w: FontWeight.w700, color: AppColors.primary)),
      ]),
    );
  }

  Widget _ingredients(Recipe r) {
    final main = r.ingredients.where((e) => e.key.isNotEmpty).toList();
    final other = r.ingredients.where((e) => e.key.isEmpty).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(color: AppColors.amberSoft, borderRadius: BorderRadius.circular(14)),
        child: Text('Quy ước đo: 1 muỗng canh ≈ 15 ml · 1 muỗng cà phê ≈ 5 ml · 1 chén ≈ 200 ml. Định lượng cho ${r.servings} người.',
            style: tx(12.5, height: 1.45)),
      ),
      if (main.isNotEmpty) ...[
        Text('Nguyên liệu chính', style: tx(13, w: FontWeight.w700, color: AppColors.muted)),
        const SizedBox(height: 10),
        ...main.map(_ingRow),
      ],
      if (other.isNotEmpty) ...[
        const SizedBox(height: 10),
        Text('Gia vị & nguyên liệu khác', style: tx(13, w: FontWeight.w700, color: AppColors.muted)),
        const SizedBox(height: 10),
        ...other.map(_ingRow),
      ],
      if (r.tips.isNotEmpty) ...[
        const SizedBox(height: 16),
        _tips(r),
      ],
    ]);
  }

  Widget _tips(Recipe r) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.amberSoft, borderRadius: BorderRadius.circular(18)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('💡 Lưu ý khi nấu', style: tx(14, w: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final t in r.tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('•  $t', style: tx(13.5, height: 1.5)),
            ),
        ]),
      );

  Widget _steps(Recipe r) {
    return Column(children: [
      for (var i = 0; i < r.steps.length; i++)
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: Text('${i + 1}', style: tx(15, w: FontWeight.w800, color: Colors.white)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(r.steps[i].title, style: tx(16, w: FontWeight.w700))),
              if (r.steps[i].minutes > 0) Pill('${r.steps[i].minutes} phút', icon: Icons.timer_outlined, bg: AppColors.amberSoft, fg: const Color(0xFF9A6A12)),
            ]),
            const SizedBox(height: 12),
            if (r.steps[i].imageUrl.isNotEmpty) ...[
              FoodImage(imageUrl: r.steps[i].imageUrl, emoji: r.steps[i].emoji, colors: r.colors, height: 170, radius: 16, size: 64),
              const SizedBox(height: 12),
            ],
            Text(r.steps[i].text, style: tx(14.5, color: const Color(0xFF4F4036), height: 1.6)),
          ]),
        ),
    ]);
  }
}

class _Reviews extends StatefulWidget {
  final Recipe recipe;
  final List<Comment> comments;
  const _Reviews({required this.recipe, required this.comments});
  @override
  State<_Reviews> createState() => _ReviewsState();
}

class _ReviewsState extends State<_Reviews> {
  int _stars = 0;
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_stars == 0) {
      toast(context, 'Vui lòng chọn số sao đánh giá');
      return;
    }
    if (_c.text.trim().isEmpty) {
      toast(context, 'Vui lòng nhập nội dung bình luận');
      return;
    }
    final err = await app.addComment(widget.recipe.id, _stars, _c.text.trim());
    if (!mounted) return;
    if (err != null) {
      toast(context, err);
      return;
    }
    _c.clear();
    setState(() => _stars = 0);
    toast(context, 'Cảm ơn bạn đã đánh giá!');
  }

  double _share(int s) =>
      widget.comments.isEmpty ? 0.0 : widget.comments.where((c) => c.stars == s).length / widget.comments.length;

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line)),
        child: Row(children: [
          Column(children: [
            Text(r.rating.toStringAsFixed(1), style: hd(44, color: AppColors.primary)),
            StarRating(r.rating, size: 18),
            const SizedBox(height: 4),
            Text('${r.ratingCount} đánh giá', style: tx(12, color: AppColors.muted)),
          ]),
          const SizedBox(width: 24),
          Expanded(
            child: Column(children: [
              for (var s = 5; s >= 1; s--)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(children: [
                    Text('$s', style: tx(12, w: FontWeight.w600)),
                    const Icon(Icons.star_rounded, size: 13, color: AppColors.amber),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                            value: _share(s),
                            minHeight: 7,
                            backgroundColor: AppColors.line,
                            color: AppColors.amber),
                      ),
                    ),
                  ]),
                ),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(22)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Đánh giá của bạn', style: tx(14.5, w: FontWeight.w700)),
          const SizedBox(height: 8),
          Row(children: [
            for (var i = 1; i <= 5; i++)
              GestureDetector(
                onTap: () => setState(() => _stars = i),
                child: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(i <= _stars ? Icons.star_rounded : Icons.star_outline_rounded, size: 34, color: AppColors.amber),
                ),
              ),
          ]),
          const SizedBox(height: 10),
          TextField(controller: _c, minLines: 2, maxLines: 4, decoration: const InputDecoration(hintText: 'Chia sẻ cảm nhận của bạn về món này…')),
          const SizedBox(height: 12),
          Align(alignment: Alignment.centerRight, child: ElevatedButton.icon(onPressed: _send, icon: const Icon(Icons.send_rounded, size: 18), label: const Text('Gửi bình luận'))),
        ]),
      ),
      const SizedBox(height: 18),
      if (widget.comments.isEmpty)
        Padding(padding: const EdgeInsets.all(12), child: Text('Chưa có bình luận nào. Hãy là người đầu tiên!', style: tx(13.5, color: AppColors.muted)))
      else
        for (final c in widget.comments)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.line)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AvatarCircle(c.avatar, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(c.user, style: tx(14, w: FontWeight.w700)),
                    const SizedBox(width: 8),
                    Text(fmtDMY(c.date), style: tx(11.5, color: AppColors.muted)),
                  ]),
                  const SizedBox(height: 2),
                  StarRating(c.stars.toDouble(), size: 14),
                  const SizedBox(height: 6),
                  Text(c.text, style: tx(14, height: 1.5)),
                ]),
              ),
            ]),
          ),
    ]);
  }
}
