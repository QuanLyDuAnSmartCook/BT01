import 'package:flutter/material.dart';
import '../../core/responsive.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';

/// Quản lý người dùng: xem danh sách, tìm kiếm, lọc theo vai trò, khóa / mở khóa tài khoản.
class AdminUsers extends StatefulWidget {
  const AdminUsers({super.key});
  @override
  State<AdminUsers> createState() => _AdminUsersState();
}

class _AdminUsersState extends State<AdminUsers> {
  String _q = '';
  UserRole? _role;

  void _toggle(AppUser u) {
    if (u.id == app.user?.id) {
      toast(context, 'Bạn không thể khóa chính tài khoản của mình.');
      return;
    }
    app.toggleLock(u);
    toast(context, u.locked ? 'Đã khóa tài khoản ${u.name}' : 'Đã mở khóa tài khoản ${u.name}');
  }

  void _detail(AppUser u) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        content: SizedBox(
          width: 380,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            AvatarCircle(u.avatar, size: 72),
            const SizedBox(height: 12),
            Text(u.name, style: hd(22)),
            Text(u.email, style: tx(13, color: AppColors.muted)),
            const SizedBox(height: 14),
            Wrap(spacing: 8, children: [Pill(u.role.label), Pill(u.locked ? 'Đã khóa' : 'Hoạt động', bg: u.locked ? const Color(0xFFFFE9E9) : AppColors.greenSoft, fg: u.locked ? Colors.redAccent : AppColors.green)]),
            const SizedBox(height: 14),
            Text('Tham gia: ${fmtDMY(u.joined)}', style: tx(13)),
            if (u.diets.isNotEmpty) ...[const SizedBox(height: 6), Text('Sở thích: ${u.diets.join(', ')}', textAlign: TextAlign.center, style: tx(13, color: AppColors.muted))],
            const SizedBox(height: 18),
            Align(alignment: Alignment.centerLeft, child: Text('Đổi vai trò', style: tx(12.5, w: FontWeight.w700, color: AppColors.muted))),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final r in UserRole.values)
                FilterPill(
                  label: r.label,
                  selected: u.role == r,
                  onTap: () async {
                    if (u.id == app.user?.id) {
                      toast(context, 'Bạn không thể tự đổi vai trò của chính mình.');
                      return;
                    }
                    final err = await app.setRole(u, r);
                    if (!mounted) return;
                    Navigator.of(c).pop();
                    toast(context, err ?? 'Đã đổi vai trò của ${u.name} thành ${r.label}');
                  },
                ),
            ]),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.of(c).pop(), child: const Text('Đóng'))],
      ),
    );
  }

  Widget _status(AppUser u) => Pill(u.locked ? 'Đã khóa' : 'Hoạt động', bg: u.locked ? const Color(0xFFFFE9E9) : AppColors.greenSoft, fg: u.locked ? Colors.redAccent : AppColors.green);

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final q = fold(_q);
    final list = app.users.where((u) => (_role == null || u.role == _role) && (q.isEmpty || fold(u.name).contains(q) || fold(u.email).contains(q))).toList();
    return ListView(padding: EdgeInsets.all(wide ? 28 : 16), children: [
      TextField(onChanged: (v) => setState(() => _q = v), decoration: const InputDecoration(hintText: 'Tìm theo tên hoặc email…', prefixIcon: Icon(Icons.search_rounded))),
      const SizedBox(height: 12),
      SizedBox(
        height: 44,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          FilterPill(label: 'Tất cả (${app.users.length})', selected: _role == null, onTap: () => setState(() => _role = null)),
          for (final r in UserRole.values) ...[const SizedBox(width: 8), FilterPill(label: r.label, selected: _role == r, onTap: () => setState(() => _role = r))],
        ]),
      ),
      const SizedBox(height: 16),
      if (list.isEmpty)
        const SizedBox(height: 260, child: EmptyState(emoji: '👤', title: 'Không tìm thấy người dùng', message: 'Hãy đổi từ khóa hoặc bộ lọc vai trò.'))
      else if (wide)
        Container(
          width: double.infinity,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 860),
                child: DataTable(
                  headingTextStyle: tx(12.5, w: FontWeight.w700, color: AppColors.muted),
                  dataRowMinHeight: 62,
                  dataRowMaxHeight: 62,
                  columns: const [
                    DataColumn(label: Text('NGƯỜI DÙNG')),
                    DataColumn(label: Text('EMAIL')),
                    DataColumn(label: Text('VAI TRÒ')),
                    DataColumn(label: Text('TRẠNG THÁI')),
                    DataColumn(label: Text('NGÀY THAM GIA')),
                    DataColumn(label: Text('THAO TÁC')),
                  ],
                  rows: [
                    for (final u in list)
                      DataRow(cells: [
                        DataCell(Row(children: [AvatarCircle(u.avatar, size: 36), const SizedBox(width: 10), Text(u.name, style: tx(14, w: FontWeight.w700))]), onTap: () => _detail(u)),
                        DataCell(Text(u.email, style: tx(13.5))),
                        DataCell(Text(u.role.label, style: tx(13.5))),
                        DataCell(_status(u)),
                        DataCell(Text(fmtDMY(u.joined), style: tx(13.5))),
                        DataCell(TextButton.icon(
                          onPressed: () => _toggle(u),
                          icon: Icon(u.locked ? Icons.lock_open_rounded : Icons.lock_outline_rounded, size: 18),
                          label: Text(u.locked ? 'Mở khóa' : 'Khóa'),
                        )),
                      ]),
                  ],
                ),
              ),
            ),
          ),
        )
      else
        for (final u in list)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.line)),
            child: ListTile(
              onTap: () => _detail(u),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              leading: AvatarCircle(u.avatar, size: 44),
              title: Text(u.name, style: tx(14.5, w: FontWeight.w700)),
              subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Wrap(spacing: 6, children: [Text(u.role.label, style: tx(12, color: AppColors.muted)), _status(u)])),
              trailing: IconButton(onPressed: () => _toggle(u), icon: Icon(u.locked ? Icons.lock_open_rounded : Icons.lock_outline_rounded)),
            ),
          ),
    ]);
  }
}
