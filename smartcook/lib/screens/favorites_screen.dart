import 'package:flutter/material.dart';
import '../core/responsive.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'navigation.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Món yêu thích')),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final list = app.recipes.where((r) => app.isFav(r.id)).toList();
          if (list.isEmpty) {
            return EmptyState(
              emoji: '💝',
              title: 'Chưa có món yêu thích',
              message: 'Nhấn biểu tượng trái tim ở món ăn bạn thích để lưu lại và xem nhanh tại đây.',
              action: ElevatedButton(onPressed: () => goDest(context, kExplore), child: const Text('Khám phá món ăn')),
            );
          }
          return MaxW(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              itemCount: list.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 280, mainAxisExtent: 268, crossAxisSpacing: 14, mainAxisSpacing: 14),
              itemBuilder: (_, i) => RecipeCard(list[i]),
            ),
          );
        },
      ),
    );
  }
}
