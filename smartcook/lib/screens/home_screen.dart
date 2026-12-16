import 'package:flutter/material.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'navigation.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final u = app.user!;
        final wide = isWide(context);
        final fresh = app.recipes.where((r) => r.isNew).toList();
        final popular = [...app.recipes]..sort((a, b) => b.views.compareTo(a.views));
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 78,
            titleSpacing: 20,
            title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Xin chào, ${u.name.split(' ').last} 👋', style: hd(22)),
              const SizedBox(height: 2),
              Text('Hôm nay bạn muốn nấu gì?', style: tx(13, color: AppColors.muted)),
            ]),
            actions: [
              const NotifBell(),
              const SizedBox(width: 6),
              Padding(padding: const EdgeInsets.only(right: 16), child: AvatarCircle(u.avatar, size: 42, bg: AppColors.primarySoft)),
            ],
          ),
          body: MaxW(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 6, 20, 32), children: [
              TextField(
                textInputAction: TextInputAction.search,
                onSubmitted: (v) {
                  app.setFilters(q: v);
                  goDest(context, kExplore);
                },
                decoration: const InputDecoration(
                  hintText: 'Tìm món ăn hoặc nguyên liệu…',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 18),
              _aiBanner(context, wide),
              const SizedBox(height: 22),
              const SectionTitle('Danh mục món ăn'),
              SizedBox(
                height: 98,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: app.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) {
                    final c = app.categories[i];
                    return InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        app.clearFilters();
                        app.setFilters(cat: c.id);
                        goDest(context, kExplore);
                      },
                      child: SizedBox(
                        width: 84,
                        child: Column(children: [
                          Container(
                            width: 62,
                            height: 62,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: c.color, borderRadius: BorderRadius.circular(20)),
                            child: Text(c.emoji, style: const TextStyle(fontSize: 30)),
                          ),
                          const SizedBox(height: 8),
                          Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: tx(12.5, w: FontWeight.w600)),
                        ]),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              _todayMenu(context),
              const SizedBox(height: 22),
              SectionTitle('Mới cập nhật', action: 'Xem tất cả', onAction: () {
                app.clearFilters();
                goDest(context, kExplore);
              }),
              SizedBox(
                height: 268,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: fresh.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (_, i) => SizedBox(width: 218, child: RecipeCard(fresh[i])),
                ),
              ),
              const SizedBox(height: 22),
              const SectionTitle('Được xem nhiều nhất'),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: popular.length > 6 ? 6 : popular.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 280, mainAxisExtent: 268, crossAxisSpacing: 14, mainAxisSpacing: 14),
                itemBuilder: (_, i) => RecipeCard(popular[i]),
              ),
            ]),
          ),
        );
      },
    );
  }

  Widget _aiBanner(BuildContext context, bool wide) {
    return Container(
      padding: EdgeInsets.all(wide ? 28 : 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(colors: [Color(0xFF3A2A20), Color(0xFF241812)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: softShadow,
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Pill('✨ AI nhận diện nguyên liệu', bg: Color(0x33FFFFFF), fg: Colors.white),
            const SizedBox(height: 12),
            Text('Trong bếp bạn có gì?', style: hd(wide ? 30 : 23, color: Colors.white)),
            const SizedBox(height: 8),
            Text('Chụp ảnh nguyên liệu, SmartCook gợi ý ngay những món bạn có thể nấu.',
                style: tx(13.5, color: Colors.white70, height: 1.5)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => goDest(context, kAI),
              icon: const Icon(Icons.photo_camera_outlined, size: 20),
              label: const Text('Chụp ảnh nguyên liệu'),
            ),
          ]),
        ),
        const SizedBox(width: 12),
        if (wide || MediaQuery.of(context).size.width > 380)
          const Column(children: [
            Text('🍅', style: TextStyle(fontSize: 44)),
            Text('🥚  🧅', style: TextStyle(fontSize: 40)),
            Text('🥕', style: TextStyle(fontSize: 44)),
          ]),
      ]),
    );
  }

  Widget _todayMenu(BuildContext context) {
    final today = dayOnly(DateTime.now());
    final items = app.mealsOn(today);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line), boxShadow: softShadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('📅', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(child: Text('Thực đơn hôm nay · ${wdFull(today)}, ${fmtDM(today)}', style: tx(15, w: FontWeight.w700))),
          TextButton(onPressed: () => goDest(context, kMeal), child: const Text('Mở thực đơn')),
        ]),
        const SizedBox(height: 6),
        if (items.isEmpty)
          Text('Bạn chưa lên thực đơn cho hôm nay. Hãy thêm món từ danh sách yêu thích hoặc khám phá món mới.',
              style: tx(13.5, color: AppColors.muted, height: 1.5))
        else
          for (final m in items.take(3))
            Builder(builder: (context) {
              final r = app.recipeById(m.recipeId);
              if (r == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => openRecipe(context, r.id),
                  child: Row(children: [
                    FoodImage(imageUrl: r.imageUrl, emoji: r.emoji, colors: r.colors, width: 48, height: 48, radius: 14, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${kSlots[m.slotIndex].$2} ${kSlots[m.slotIndex].$1}', style: tx(11.5, color: AppColors.muted)),
                        Text(r.name, style: tx(14.5, w: FontWeight.w600)),
                      ]),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
                  ]),
                ),
              );
            }),
      ]),
    );
  }
}
