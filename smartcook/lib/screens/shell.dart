import 'package:flutter/material.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'navigation.dart';

class _D {
  final int i;
  final String label;
  final IconData icon;
  const _D(this.i, this.label, this.icon);
}

const _dests = [
  _D(kHome, 'Trang chủ', Icons.home_rounded),
  _D(kExplore, 'Khám phá món', Icons.search_rounded),
  _D(kAI, 'Nhận diện nguyên liệu', Icons.auto_awesome_rounded),
  _D(kFav, 'Món yêu thích', Icons.favorite_rounded),
  _D(kMeal, 'Thực đơn', Icons.calendar_month_rounded),
  _D(kNoti, 'Thông báo', Icons.notifications_rounded),
  _D(kProfile, 'Tài khoản', Icons.person_rounded),
];

/// Khung ứng dụng dành cho người học: thanh bên (web/máy tính) hoặc thanh dưới (điện thoại).
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: navIndex,
      builder: (context, idx, _) {
        final wide = isWide(context);
        final cur = wide ? idx : (mobileTabs.contains(idx) ? idx : kHome);
        final stack = IndexedStack(
          index: cur,
          children: List.generate(_dests.length, (i) => destPage(i)),
        );
        if (wide) {
          return Scaffold(
            body: Row(children: [
              _Sidebar(index: cur),
              Expanded(child: stack),
            ]),
          );
        }
        return Scaffold(
          body: stack,
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
          floatingActionButton: FloatingActionButton(
            onPressed: () => push(context, destPage(kAI)),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 4,
            shape: const CircleBorder(),
            child: const Icon(Icons.auto_awesome_rounded, size: 28),
          ),
          bottomNavigationBar: BottomAppBar(
            color: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: const CircularNotchedRectangle(),
            notchMargin: 8,
            padding: EdgeInsets.zero,
            child: SizedBox(
              height: 64,
              child: Row(children: [
                _NavBtn(Icons.home_rounded, 'Trang chủ', cur == kHome, () => navIndex.value = kHome),
                _NavBtn(Icons.search_rounded, 'Khám phá', cur == kExplore, () => navIndex.value = kExplore),
                const SizedBox(width: 72),
                _NavBtn(Icons.calendar_month_rounded, 'Thực đơn', cur == kMeal, () => navIndex.value = kMeal),
                _NavBtn(Icons.person_rounded, 'Tài khoản', cur == kProfile, () => navIndex.value = kProfile),
              ]),
            ),
          ),
        );
      },
    );
  }
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavBtn(this.icon, this.label, this.selected, this.onTap);
  @override
  Widget build(BuildContext context) {
    final c = selected ? AppColors.primary : AppColors.muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: c, size: 24),
          const SizedBox(height: 2),
          Text(label, style: tx(11, w: selected ? FontWeight.w700 : FontWeight.w500, color: c)),
        ]),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final int index;
  const _Sidebar({required this.index});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 270,
      decoration: const BoxDecoration(color: Colors.white, border: Border(right: BorderSide(color: AppColors.line))),
      child: SafeArea(
        child: ListenableBuilder(
          listenable: app,
          builder: (context, _) {
            final u = app.user!;
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(padding: EdgeInsets.fromLTRB(22, 26, 22, 22), child: Logo()),
              Expanded(
                child: ListView(padding: const EdgeInsets.symmetric(horizontal: 14), children: [
                  for (final d in _dests)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Material(
                        color: index == d.i ? AppColors.primarySoft : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => navIndex.value = d.i,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                            child: Row(children: [
                              Icon(d.icon, size: 22, color: index == d.i ? AppColors.primary : AppColors.muted),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(d.label,
                                    style: tx(14.5,
                                        w: index == d.i ? FontWeight.w700 : FontWeight.w500,
                                        color: index == d.i ? AppColors.primary : AppColors.ink)),
                              ),
                              if (d.i == kAI) const Pill('AI', bg: AppColors.primary, fg: Colors.white, fontSize: 10),
                              if (d.i == kNoti && app.unread > 0) Pill('${app.unread}', fontSize: 11),
                            ]),
                          ),
                        ),
                      ),
                    ),
                ]),
              ),
              if (u.role != UserRole.learner)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: OutlinedButton.icon(
                    onPressed: () {
                      app.inAdmin = true;
                      app.touch();
                    },
                    icon: const Icon(Icons.admin_panel_settings_outlined),
                    label: const Text('Trang quản trị'),
                  ),
                ),
              Container(
                margin: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  AvatarCircle(u.avatar, size: 40, bg: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(u.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: tx(13.5, w: FontWeight.w700)),
                      Text(u.role.label, style: tx(11.5, color: AppColors.muted)),
                    ]),
                  ),
                  IconButton(onPressed: app.logout, tooltip: 'Đăng xuất', icon: const Icon(Icons.logout_rounded, size: 20)),
                ]),
              ),
            ]);
          },
        ),
      ),
    );
  }
}
