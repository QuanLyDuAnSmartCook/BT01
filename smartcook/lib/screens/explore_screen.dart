import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/responsive.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _c = TextEditingController();

  void _sync() {
    if (_c.text != app.query) _c.text = app.query;
  }

  @override
  void initState() {
    super.initState();
    _c.text = app.query;
    app.addListener(_sync);
  }

  @override
  void dispose() {
    app.removeListener(_sync);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Khám phá món ăn')),
      body: MaxW(
        child: ListenableBuilder(
          listenable: app,
          builder: (context, _) {
            final list = app.results;
            final filtering = app.query.isNotEmpty || app.categoryFilter != null || app.difficultyFilter != null;
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: TextField(
                  controller: _c,
                  onChanged: (v) => app.setFilters(q: v),
                  decoration: InputDecoration(
                    hintText: 'Tìm theo tên món hoặc nguyên liệu…',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _c.text.isEmpty
                        ? null
                        : IconButton(onPressed: () => app.setFilters(q: ''), icon: const Icon(Icons.close_rounded)),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
                  FilterPill(label: 'Tất cả', selected: app.categoryFilter == null, onTap: () => app.setFilters(resetCat: true)),
                  for (final c in app.categories) ...[
                    const SizedBox(width: 8),
                    FilterPill(label: c.name, emoji: c.emoji, selected: app.categoryFilter == c.id, onTap: () => app.setFilters(cat: c.id)),
                  ],
                ]),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
                  Center(child: Text('Độ khó:', style: tx(13, color: AppColors.muted))),
                  const SizedBox(width: 10),
                  FilterPill(label: 'Tất cả', selected: app.difficultyFilter == null, onTap: () => app.setFilters(resetDiff: true)),
                  for (final d in Difficulty.values) ...[
                    const SizedBox(width: 8),
                    FilterPill(label: d.label, selected: app.difficultyFilter == d, onTap: () => app.setFilters(diff: d)),
                  ],
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Row(children: [
                  Text('${list.length} món phù hợp', style: tx(13.5, w: FontWeight.w600, color: AppColors.muted)),
                  const Spacer(),
                  if (filtering) TextButton.icon(onPressed: app.clearFilters, icon: const Icon(Icons.filter_alt_off_outlined, size: 18), label: const Text('Xóa bộ lọc')),
                ]),
              ),
              Expanded(
                child: list.isEmpty
                    ? const EmptyState(emoji: '🔍', title: 'Không tìm thấy món phù hợp', message: 'Hãy thử từ khóa khác hoặc bỏ bớt bộ lọc để xem nhiều món hơn.')
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                        itemCount: list.length,
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 280, mainAxisExtent: 268, crossAxisSpacing: 14, mainAxisSpacing: 14),
                        itemBuilder: (_, i) => RecipeCard(list[i]),
                      ),
              ),
            ]);
          },
        ),
      ),
    );
  }
}
