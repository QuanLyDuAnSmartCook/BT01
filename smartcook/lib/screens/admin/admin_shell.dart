import 'package:flutter/material.dart';
import '../../core/responsive.dart';
import '../../core/theme.dart';
import '../../data/mappers.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import 'admin_content.dart';
import 'admin_users.dart';

class _Item {
  final String label;
  final IconData icon;
  final Widget page;
  const _Item(this.label, this.icon, this.page);
}

/// Khu vực quản trị (Web): Tổng quan – Nội dung – Người dùng. Người tạo nội dung chỉ thấy "Nội dung".
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _i = 0;

  void _exit() {
    app.inAdmin = false;
    app.touch();
  }

  @override
  Widget build(BuildContext context) {
    final u = app.user!;
    if (u.role == UserRole.learner) {
      return Scaffold(
        body: EmptyState(
          emoji: '🔒',
          title: 'Bạn không có quyền truy cập',
          message: 'Tài khoản thông thường không thể sử dụng chức năng quản trị.',
          action: ElevatedButton(onPressed: _exit, child: const Text('Quay lại ứng dụng')),
        ),
      );
    }
    final isAdmin = u.role == UserRole.admin;
    final items = <_Item>[
      if (isAdmin) const _Item('Tổng quan', Icons.dashboard_rounded, AdminDashboard()),
      const _Item('Quản lý nội dung', Icons.restaurant_menu_rounded, AdminContent()),
      if (isAdmin) const _Item('Người dùng', Icons.people_alt_rounded, AdminUsers()),
    ];
    if (_i >= items.length) _i = 0;
    final wide = isWide(context);
    final page = ListenableBuilder(listenable: app, builder: (_, __) => items[_i].page);

    Widget nav({bool dark = true}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(padding: EdgeInsets.fromLTRB(22, 28, 22, 6), child: Logo(light: true, size: 20)),
          Padding(padding: const EdgeInsets.fromLTRB(24, 0, 22, 22), child: Text('Trang quản trị', style: tx(12, color: Colors.white54))),
          for (var k = 0; k < items.length; k++)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
              child: Material(
                color: _i == k ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    setState(() => _i = k);
                    if (!wide) Navigator.of(context).maybePop();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    child: Row(children: [
                      Icon(items[k].icon, size: 21, color: _i == k ? Colors.white : Colors.white60),
                      const SizedBox(width: 12),
                      Text(items[k].label, style: tx(14.5, w: _i == k ? FontWeight.w700 : FontWeight.w500, color: _i == k ? Colors.white : Colors.white70)),
                    ]),
                  ),
                ),
              ),
            ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
            child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              leading: const Icon(Icons.open_in_new_rounded, color: Colors.white60, size: 20),
              title: Text('Về ứng dụng', style: tx(14, color: Colors.white70)),
              onTap: _exit,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
            child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              leading: const Icon(Icons.logout_rounded, color: Colors.white60, size: 20),
              title: Text('Đăng xuất', style: tx(14, color: Colors.white70)),
              onTap: app.logout,
            ),
          ),
        ]);

    if (wide) {
      return Scaffold(
        body: Row(children: [
          Container(width: 260, color: AppColors.dark, child: SafeArea(child: nav())),
          Expanded(
            child: Column(children: [
              Container(
                height: 68,
                padding: const EdgeInsets.symmetric(horizontal: 28),
                decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: AppColors.line))),
                child: Row(children: [
                  Text(items[_i].label, style: hd(22)),
                  const Spacer(),
                  Text(u.name, style: tx(14, w: FontWeight.w700)),
                  const SizedBox(width: 10),
                  Pill(u.role.label),
                  const SizedBox(width: 10),
                  AvatarCircle(u.avatar, size: 38),
                ]),
              ),
              Expanded(child: page),
            ]),
          ),
        ]),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(items[_i].label)),
      drawer: Drawer(backgroundColor: AppColors.dark, child: SafeArea(child: nav())),
      body: page,
    );
  }
}

// ======================================================================
// Tổng quan
// ======================================================================
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    // Số liệu thống kê lấy từ API /admin/stats (tính trên toàn bộ dữ liệu hệ thống).
    app.loadStats();
  }

  int _i(Object? v) => v is num ? v.toInt() : 0;
  Map<String, dynamic> _m(Object? v) => v is Map ? v.cast<String, dynamic>() : <String, dynamic>{};

  Widget _stat(String label, String value, IconData i, Color bg, Color fg, String note) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line), boxShadow: softShadow),
        child: Row(children: [
          Container(width: 52, height: 52, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)), child: Icon(i, color: fg, size: 26)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: tx(12.5, color: AppColors.muted)),
              Text(value, style: hd(26)),
              Text(note, style: tx(11.5, w: FontWeight.w600, color: AppColors.green)),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final st = app.stats;
    final su = _m(st?['users']);
    final sr = _m(st?['recipes']);
    final se = _m(st?['engagement']);

    final usersTotal = st != null ? _i(su['total']) : app.users.length;
    final usersNew = st != null ? _i(su['newLast7Days']) : app.users.where((u) => DateTime.now().difference(u.joined).inDays < 7).length;
    final recipesTotal = st != null ? _i(sr['total']) : app.recipes.length;
    final totalViews = st != null ? _i(sr['totalViews']) : app.totalViews;
    final avg = st != null ? ((sr['avgRating'] as num?)?.toDouble() ?? 0.0) : app.avgRating;

    final List<Recipe> top = st != null
        ? [for (final r in ((st['popularRecipes'] as List?) ?? const [])) recipeFrom((r as Map).cast<String, dynamic>())]
        : ([...app.recipes]..sort((a, b) => b.views.compareTo(a.views)));
    final maxV = top.isEmpty || top.first.views == 0 ? 1 : top.first.views;
    final newest = [...app.users]..sort((a, b) => b.joined.compareTo(a.joined));

    // Lượt xem 7 ngày: từ API; chế độ dữ liệu mẫu dùng số minh họa.
    List<int> data;
    List<DateTime> days;
    final weekly = (st?['weeklyViews'] as List?) ?? const [];
    if (weekly.length == 7) {
      data = [for (final w in weekly) _i((w as Map)['views'])];
      days = [for (final w in weekly) DateTime.tryParse('${(w as Map)['date']}') ?? DateTime.now()];
    } else {
      data = MockData.weeklyViews;
      days = List.generate(7, (i) => dayOnly(DateTime.now()).subtract(Duration(days: 6 - i)));
    }
    final peak = data.fold<int>(1, (a, b) => b > a ? b : a);

    final chart = _card(
      'Lượt xem nội dung 7 ngày qua',
      SizedBox(
        height: 210,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  Text(fmtNum(data[i]), style: tx(11, w: FontWeight.w600, color: AppColors.muted)),
                  const SizedBox(height: 4),
                  Container(
                    height: 150 * data[i] / peak,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                      gradient: LinearGradient(
                          colors: i == 6 ? const [Color(0xFFF58A63), AppColors.primary] : const [Color(0xFFFFD9C9), Color(0xFFFFB79B)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(wdShort(days[i]), style: tx(12, w: FontWeight.w600)),
                ]),
              ),
            ),
        ]),
      ),
    );

    final popular = _card(
      'Công thức phổ biến',
      Column(children: [
        for (var i = 0; i < top.length && i < 5; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(children: [
              SizedBox(width: 22, child: Text('${i + 1}', style: tx(14, w: FontWeight.w800, color: AppColors.primary))),
              FoodImage(imageUrl: top[i].imageUrl, emoji: top[i].emoji, colors: top[i].colors, width: 40, height: 40, radius: 12, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(top[i].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: tx(13.5, w: FontWeight.w600)),
                  const SizedBox(height: 5),
                  ClipRRect(borderRadius: BorderRadius.circular(5), child: LinearProgressIndicator(value: top[i].views / maxV, minHeight: 6, backgroundColor: AppColors.line, color: AppColors.primary)),
                ]),
              ),
              const SizedBox(width: 12),
              Text('${fmtNum(top[i].views)} lượt', style: tx(12.5, w: FontWeight.w700)),
            ]),
          ),
      ]),
    );

    final recent = _card(
      'Người dùng mới',
      Column(children: [
        for (final u in newest.take(5))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
              AvatarCircle(u.avatar, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(u.name, style: tx(13.5, w: FontWeight.w600)),
                  Text(u.email, style: tx(11.5, color: AppColors.muted)),
                ]),
              ),
              Text(fmtDM(u.joined), style: tx(12, color: AppColors.muted)),
            ]),
          ),
      ]),
    );

    final byCat = _card(
      'Số công thức theo danh mục',
      Column(children: [
        for (final c in app.categories)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(children: [
              Text(c.emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 10),
              Expanded(child: Text(c.name, style: tx(13.5, w: FontWeight.w600))),
              Text('${app.recipes.where((r) => r.categoryId == c.id).length}', style: tx(13.5, w: FontWeight.w800, color: AppColors.primary)),
            ]),
          ),
      ]),
    );

    final stats = [
      _stat('Người dùng', '$usersTotal', Icons.people_alt_rounded, AppColors.primarySoft, AppColors.primary, '$usersNew mới trong 7 ngày'),
      _stat('Công thức', '$recipesTotal', Icons.menu_book_rounded, AppColors.greenSoft, AppColors.green, '${app.recipes.where((r) => r.isNew).length} món mới'),
      _stat('Lượt xem', fmtNum(totalViews), Icons.visibility_rounded, AppColors.amberSoft, const Color(0xFF9A6A12), st != null ? '${fmtNum(_i(se['favorites']))} lượt yêu thích' : 'dữ liệu mẫu'),
      _stat('Đánh giá TB', avg.toStringAsFixed(1), Icons.star_rounded, const Color(0xFFEDE7FF), const Color(0xFF6B4FD6), st != null ? '${fmtNum(_i(se['comments']))} bình luận' : 'trên thang 5 sao'),
    ];

    return ListView(padding: EdgeInsets.all(wide ? 28 : 16), children: [
      LayoutBuilder(builder: (context, box) {
        final cols = box.maxWidth >= 980 ? 4 : (box.maxWidth >= 520 ? 2 : 1);
        final w = (box.maxWidth - 16 * (cols - 1)) / cols;
        return Wrap(spacing: 16, runSpacing: 16, children: [for (final s in stats) SizedBox(width: w, child: s)]);
      }),
      const SizedBox(height: 20),
      if (wide) ...[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 3, child: chart), const SizedBox(width: 20), Expanded(flex: 2, child: popular)]),
        const SizedBox(height: 20),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: recent), const SizedBox(width: 20), Expanded(child: byCat)]),
        const SizedBox(height: 20),
        const _SendNotificationCard(),
      ] else ...[chart, const SizedBox(height: 16), popular, const SizedBox(height: 16), recent, const SizedBox(height: 16), byCat, const SizedBox(height: 16), const _SendNotificationCard()],
    ]);
  }

  Widget _card(String title, Widget child) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.line), boxShadow: softShadow),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: tx(15.5, w: FontWeight.w800)),
          const SizedBox(height: 16),
          child,
        ]),
      );
}

/// Quản trị viên gửi thông báo nội dung/bài hướng dẫn mới tới người dùng (hạng mục 16).
class _SendNotificationCard extends StatefulWidget {
  const _SendNotificationCard();
  @override
  State<_SendNotificationCard> createState() => _SendNotificationCardState();
}

class _SendNotificationCardState extends State<_SendNotificationCard> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  String? _recipeId;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_title.text.trim().length < 2) {
      toast(context, 'Vui lòng nhập tiêu đề thông báo');
      return;
    }
    setState(() => _busy = true);
    final err = await app.sendNotification(_title.text.trim(), _body.text.trim(), _recipeId);
    if (!mounted) return;
    setState(() => _busy = false);
    if (err != null) {
      toast(context, err);
      return;
    }
    _title.clear();
    _body.clear();
    setState(() => _recipeId = null);
    toast(context, 'Đã gửi thông báo tới người dùng');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.line), boxShadow: softShadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Gửi thông báo nội dung mới', style: tx(15.5, w: FontWeight.w800)),
        const SizedBox(height: 14),
        TextField(controller: _title, decoration: const InputDecoration(labelText: 'Tiêu đề')),
        const SizedBox(height: 12),
        TextField(controller: _body, minLines: 2, maxLines: 3, decoration: const InputDecoration(labelText: 'Nội dung')),
        const SizedBox(height: 12),
        DropdownButtonFormField<String?>(
          value: _recipeId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Liên kết tới công thức (tùy chọn)'),
          items: [
            const DropdownMenuItem<String?>(value: null, child: Text('Không liên kết')),
            for (final r in app.recipes) DropdownMenuItem<String?>(value: r.id, child: Text(r.name, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) => setState(() => _recipeId = v),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton.icon(
            onPressed: _busy ? null : _send,
            icon: const Icon(Icons.send_rounded, size: 18),
            label: const Text('Gửi thông báo'),
          ),
        ),
      ]),
    );
  }
}
