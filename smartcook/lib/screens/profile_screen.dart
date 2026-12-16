import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/responsive.dart';
import '../core/theme.dart';
import '../data/mappers.dart' show absUrl;
import '../data/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'navigation.dart';

const kDietOptions = ['Ăn chay', 'Không cay', 'Không hải sản', 'Món nhanh dưới 30 phút', 'Món truyền thống', 'Món ngọt'];
const kAvatars = ['👩‍🍳', '🧑‍🍳', '👨‍🍳', '🧑', '👩', '👦', '👧', '🧔', '🐱', '🦊', '🐼', '🍳'];

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tài khoản')),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final u = app.user!;
          final favCount = app.favorites.length;
          return MaxW(
            w: 720,
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 36), children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: const LinearGradient(colors: [Color(0xFFF06A3C), Color(0xFFC63F1A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  boxShadow: softShadow,
                ),
                child: Row(children: [
                  Stack(clipBehavior: Clip.none, children: [
                    AvatarCircle(u.avatar, size: 78, bg: Colors.white),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: GestureDetector(
                        onTap: () => push(context, const EditProfileScreen()),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(color: AppColors.dark, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                          child: const Icon(Icons.edit_rounded, size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(u.name, style: hd(23, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(u.email, style: tx(13, color: Colors.white70)),
                      const SizedBox(height: 10),
                      Pill(u.role.label, bg: const Color(0x33FFFFFF), fg: Colors.white),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              Row(children: [
                _stat('$favCount', 'Món yêu thích', Icons.favorite_rounded),
                const SizedBox(width: 10),
                _stat('${app.meals.length}', 'Món trong thực đơn', Icons.calendar_month_rounded),
              ]),
              const SizedBox(height: 18),
              if (u.diets.isNotEmpty) ...[
                Text('Sở thích ăn uống', style: tx(13, w: FontWeight.w700, color: AppColors.muted)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [for (final d in u.diets) Pill(d, bg: AppColors.greenSoft, fg: AppColors.green, fontSize: 12.5)]),
                const SizedBox(height: 18),
              ],
              _menu(Icons.person_outline_rounded, 'Chỉnh sửa thông tin cá nhân', () => push(context, const EditProfileScreen())),
              _menu(Icons.favorite_border_rounded, 'Món ăn yêu thích', () => goDest(context, kFav)),
              _menu(Icons.notifications_none_rounded, 'Thông báo', () => goDest(context, kNoti), badge: app.unread),
              _menu(Icons.auto_awesome_outlined, 'Nhận diện nguyên liệu bằng AI', () => goDest(context, kAI)),
              if (u.role != UserRole.learner)
                _menu(Icons.admin_panel_settings_outlined, 'Trang quản trị', () {
                  app.inAdmin = true;
                  app.touch();
                }),
              _menu(Icons.lock_reset_rounded, 'Đổi mật khẩu', () => _changePassword(context)),
              _menu(Icons.logout_rounded, 'Đăng xuất', () => _confirmLogout(context), danger: true),
            ]),
          );
        },
      ),
    );
  }

  void _changePassword(BuildContext context) {
    final cur = TextEditingController();
    final n1 = TextEditingController();
    final n2 = TextEditingController();
    final form = GlobalKey<FormState>();
    String? err;
    bool busy = false;
    showDialog(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, setD) => AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text('Đổi mật khẩu', style: hd(20)),
          content: SizedBox(
            width: 420,
            child: Form(
              key: form,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(controller: cur, obscureText: true, decoration: const InputDecoration(labelText: 'Mật khẩu hiện tại (bỏ trống nếu đăng nhập bằng Google)')),
                const SizedBox(height: 12),
                TextFormField(controller: n1, obscureText: true, decoration: const InputDecoration(labelText: 'Mật khẩu mới'), validator: (v) => (v ?? '').length < 6 ? 'Tối thiểu 6 ký tự' : null),
                const SizedBox(height: 12),
                TextFormField(controller: n2, obscureText: true, decoration: const InputDecoration(labelText: 'Nhập lại mật khẩu mới'), validator: (v) => v != n1.text ? 'Không khớp' : null),
                if (err != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(err!, style: tx(13, color: Colors.redAccent))),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(d).pop(), child: const Text('Hủy')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(90, 44)),
              onPressed: busy
                  ? null
                  : () async {
                      if (!form.currentState!.validate()) return;
                      setD(() {
                        busy = true;
                        err = null;
                      });
                      final e = await app.changePassword(cur.text, n1.text);
                      if (e != null) {
                        setD(() {
                          busy = false;
                          err = e;
                        });
                        return;
                      }
                      if (d.mounted) Navigator.of(d).pop();
                      messengerKey.currentState?.showSnackBar(const SnackBar(content: Text('Đã đổi mật khẩu. Vui lòng đăng nhập lại.')));
                      navIndex.value = kHome;
                      app.logout();
                    },
              child: const Text('Đổi mật khẩu'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text('Đăng xuất?', style: hd(20)),
        content: Text('Bạn có chắc muốn đăng xuất khỏi SmartCook?', style: tx(14)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 44)),
            onPressed: () {
              Navigator.of(context).pop();
              navIndex.value = kHome;
              app.logout();
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  Widget _stat(String v, String l, IconData i) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.line)),
          child: Row(children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(14)), child: Icon(i, color: AppColors.primary, size: 22)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(v, style: hd(22)),
                Text(l, style: tx(11.5, color: AppColors.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
              ]),
            ),
          ]),
        ),
      );

  Widget _menu(IconData i, String t, VoidCallback onTap, {bool danger = false, int badge = 0}) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.line)),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          onTap: onTap,
          leading: Icon(i, color: danger ? Colors.redAccent : AppColors.primary),
          title: Text(t, style: tx(14.5, w: FontWeight.w600, color: danger ? Colors.redAccent : AppColors.ink)),
          trailing: badge > 0 ? Pill('$badge') : const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ),
      );
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: app.user!.name);
  late String _avatar = app.user!.avatar;
  late final Set<String> _diets = {...app.user!.diets};

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _uploadAvatar() async {
    try {
      final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
      if (f == null) return;
      final bytes = await f.readAsBytes();
      final (path, err) = await app.uploadImage(bytes, f.name.isEmpty ? 'avatar.jpg' : f.name);
      if (!mounted) return;
      if (err != null || path == null) {
        toast(context, err ?? 'Tải ảnh thất bại.');
        return;
      }
      setState(() => _avatar = absUrl(path));
    } catch (e) {
      if (mounted) toast(context, 'Không chọn được ảnh: $e');
    }
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    app.updateProfile(name: _name.text.trim(), avatar: _avatar, diets: _diets);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final u = app.user!;
    return Scaffold(
      appBar: AppBar(title: const Text('Chỉnh sửa thông tin')),
      body: MaxW(
        w: 640,
        child: Form(
          key: _form,
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 120), children: [
            Center(child: AvatarCircle(_avatar, size: 96)),
            const SizedBox(height: 14),
            Text('Ảnh đại diện', style: tx(13, w: FontWeight.w700, color: AppColors.muted)),
            const SizedBox(height: 10),
            Wrap(spacing: 10, runSpacing: 10, children: [
              for (final a in kAvatars)
                GestureDetector(
                  onTap: () => setState(() => _avatar = a),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: a == _avatar ? AppColors.primary : Colors.transparent, width: 2.5)),
                    child: AvatarCircle(a, size: 48, bg: Colors.white),
                  ),
                ),
            ]),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _uploadAvatar,
              icon: const Icon(Icons.upload_rounded, size: 20),
              label: const Text('Tải ảnh lên'),
            ),
            const SizedBox(height: 22),
            TextFormField(
              controller: _name,
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(labelText: 'Họ và tên', prefixIcon: Icon(Icons.person_outline_rounded)),
              validator: (v) => (v ?? '').trim().length < 2 ? 'Vui lòng nhập họ tên' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              initialValue: u.email,
              enabled: false,
              decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline_rounded)),
            ),
            const SizedBox(height: 24),
            Text('Sở thích ăn uống', style: hd(19)),
            const SizedBox(height: 4),
            Text('Giúp chúng tôi ưu tiên món phù hợp với khẩu vị của bạn.', style: tx(12.5, color: AppColors.muted)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final d in kDietOptions)
                FilterPill(
                  label: d,
                  selected: _diets.contains(d),
                  onTap: () => setState(() {
                    if (!_diets.remove(d)) _diets.add(d);
                  }),
                ),
            ]),
          ]),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.line))),
        child: MaxW(w: 640, child: ElevatedButton(onPressed: _save, child: const Text('Lưu thay đổi'))),
      ),
    );
  }
}
