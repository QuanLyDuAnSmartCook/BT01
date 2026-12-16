import 'package:flutter/material.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'navigation.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        actions: [
          ListenableBuilder(
            listenable: app,
            builder: (_, __) => app.unread == 0
                ? const SizedBox.shrink()
                : TextButton(onPressed: app.markAllRead, child: const Text('Đánh dấu đã đọc')),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final list = app.notifications;
          if (list.isEmpty) {
            return const EmptyState(emoji: '🔔', title: 'Chưa có thông báo', message: 'Khi có công thức hoặc bài hướng dẫn mới, bạn sẽ nhận được thông báo tại đây.');
          }
          return MaxW(
            w: 760,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final n = list[i];
                final r = n.recipeId == null ? null : app.recipeById(n.recipeId!);
                return Material(
                  color: n.read ? Colors.white : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      app.markRead(n);
                      if (r != null) openRecipe(context, r.id);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (r != null)
                          FoodImage(imageUrl: r.imageUrl, emoji: r.emoji, colors: r.colors, width: 58, height: 58, radius: 16, size: 28)
                        else
                          const AvatarCircle('🔔', size: 58),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(n.title, style: tx(14.5, w: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(n.body, style: tx(13, color: const Color(0xFF5A4B40), height: 1.45)),
                            const SizedBox(height: 6),
                            Text(n.when, style: tx(11.5, color: AppColors.muted)),
                          ]),
                        ),
                        if (!n.read)
                          Container(margin: const EdgeInsets.only(top: 6, left: 8), width: 10, height: 10, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                      ]),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
