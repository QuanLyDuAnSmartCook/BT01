import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/google_button.dart';
import 'reset_password_screen.dart';

enum _Mode { login, register, forgot }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  _Mode _mode = _Mode.login;
  bool _obscure = true;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _pass2.dispose();
    super.dispose();
  }

  void _switch(_Mode m) => setState(() {
        _mode = m;
        _error = null;
        _sent = false;
      });

  bool _busy = false;

  Future<void> _google(String idToken) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await app.loginWithGoogle(idToken);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final email = _email.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    String? err;
    if (_mode == _Mode.forgot) {
      err = await app.forgotPassword(email);
      if (!mounted) return;
      setState(() {
        _busy = false;
        if (err == null) {
          _sent = true;
        } else {
          _error = err;
        }
      });
      return;
    }
    err = _mode == _Mode.login ? await app.login(email, _pass.text) : await app.register(_name.text.trim(), email, _pass.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = err;
    });
  }

  String? _vEmail(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Vui lòng nhập email';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) return 'Email không hợp lệ';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(builder: (context, box) {
        final wide = box.maxWidth >= 900;
        if (wide) {
          return Row(children: [
            const Expanded(flex: 5, child: _Hero()),
            Expanded(flex: 4, child: _pane(false)),
          ]);
        }
        return _pane(true);
      }),
    );
  }

  Widget _pane(bool compact) {
    return Container(
      color: AppColors.bg,
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: compact ? 22 : 48, vertical: compact ? 0 : 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (compact) ...[
                const SizedBox(height: 48),
                const Center(child: Logo(size: 26)),
                const SizedBox(height: 10),
                Text('Học nấu ăn thông minh, từng bước dễ dàng',
                    textAlign: TextAlign.center, style: tx(14, color: AppColors.muted)),
                const SizedBox(height: 28),
              ],
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: KeyedSubtree(key: ValueKey('$_mode$_sent'), child: _formBody()),
              ),
              if (compact) const SizedBox(height: 32),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _formBody() {
    if (_mode == _Mode.forgot && _sent) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: Container(width: 84, height: 84, alignment: Alignment.center, decoration: const BoxDecoration(color: AppColors.greenSoft, shape: BoxShape.circle), child: const Text('📩', style: TextStyle(fontSize: 40)))),
        const SizedBox(height: 20),
        Text('Kiểm tra email của bạn', textAlign: TextAlign.center, style: hd(26)),
        const SizedBox(height: 10),
        Text('Chúng tôi đã gửi liên kết đặt lại mật khẩu đến ${_email.text.trim()}. Liên kết có hiệu lực trong 30 phút.',
            textAlign: TextAlign.center, style: tx(14, color: AppColors.muted, height: 1.5)),
        const SizedBox(height: 26),
        if (app.devResetLink != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.amberSoft, borderRadius: BorderRadius.circular(14)),
            child: Text('Chế độ phát triển (chưa cấu hình SMTP): máy chủ không gửi email thật.', style: tx(12.5, height: 1.45)),
          ),
          const SizedBox(height: 10),
        ],
        OutlinedButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ResetPasswordScreen(initialToken: AppState.tokenFromUri(Uri.tryParse(app.devResetLink ?? '') ?? Uri()) ?? ''))),
          child: Text(app.devResetLink != null ? 'Mở trang đặt lại mật khẩu' : 'Tôi đã có mã đặt lại mật khẩu'),
        ),
        const SizedBox(height: 10),
        ElevatedButton(onPressed: () => _switch(_Mode.login), child: const Text('Quay lại đăng nhập')),
      ]);
    }
    final login = _mode == _Mode.login;
    final reg = _mode == _Mode.register;
    final title = login ? 'Chào mừng trở lại!' : reg ? 'Tạo tài khoản mới' : 'Quên mật khẩu?';
    final sub = login
        ? 'Đăng nhập để tiếp tục hành trình nấu ăn của bạn.'
        : reg
            ? 'Đăng ký miễn phí để lưu món yêu thích và lên thực đơn.'
            : 'Nhập email đã đăng ký, chúng tôi sẽ gửi liên kết đặt lại mật khẩu.';
    return Form(
      key: _form,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(title, style: hd(30)),
        const SizedBox(height: 8),
        Text(sub, style: tx(14, color: AppColors.muted, height: 1.5)),
        const SizedBox(height: 24),
        if (reg) ...[
          TextFormField(
            controller: _name,
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Họ và tên', prefixIcon: Icon(Icons.person_outline_rounded)),
            validator: (v) => (v ?? '').trim().length < 2 ? 'Vui lòng nhập họ tên' : null,
          ),
          const SizedBox(height: 14),
        ],
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline_rounded)),
          validator: _vEmail,
        ),
        if (!_mode.name.startsWith('forgot')) ...[
          const SizedBox(height: 14),
          TextFormField(
            controller: _pass,
            obscureText: _obscure,
            textInputAction: reg ? TextInputAction.next : TextInputAction.done,
            onFieldSubmitted: (_) => login ? _submit() : null,
            decoration: InputDecoration(
              labelText: 'Mật khẩu',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined)),
            ),
            validator: (v) => (v ?? '').length < 6 ? 'Mật khẩu tối thiểu 6 ký tự' : null,
          ),
        ],
        if (reg) ...[
          const SizedBox(height: 14),
          TextFormField(
            controller: _pass2,
            obscureText: _obscure,
            decoration: const InputDecoration(labelText: 'Nhập lại mật khẩu', prefixIcon: Icon(Icons.lock_reset_rounded)),
            validator: (v) => v != _pass.text ? 'Mật khẩu nhập lại không khớp' : null,
          ),
        ],
        if (login)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: () => _switch(_Mode.forgot), child: const Text('Quên mật khẩu?')),
          )
        else
          const SizedBox(height: 10),
        if (_error != null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFFFE9E9), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(_error!, style: tx(13, color: const Color(0xFFB02A2A)))),
            ]),
          ),
        ElevatedButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
              : Text(login ? 'Đăng nhập' : reg ? 'Đăng ký' : 'Gửi liên kết đặt lại'),
        ),
        if (!_mode.name.startsWith('forgot')) ...[
          const SizedBox(height: 14),
          Row(children: [
            const Expanded(child: Divider()),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('hoặc', style: tx(12.5, color: AppColors.muted))),
            const Expanded(child: Divider()),
          ]),
          const SizedBox(height: 14),
          GoogleSignInButton(onToken: _google, onError: (m) => setState(() => _error = m)),
        ],
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(login ? 'Chưa có tài khoản?' : reg ? 'Đã có tài khoản?' : 'Nhớ mật khẩu rồi?', style: tx(14, color: AppColors.muted)),
          TextButton(
              onPressed: () => _switch(login ? _Mode.register : _Mode.login),
              child: Text(login ? 'Đăng ký ngay' : 'Đăng nhập')),
        ]),
        if (login) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.amberSoft, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Tài khoản demo (mật khẩu: 123456)', style: tx(12.5, w: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _demo('Người học', 'hoc@smartcook.vn'),
                _demo('Quản trị viên', 'admin@smartcook.vn'),
                _demo('Người tạo nội dung', 'nd@smartcook.vn'),
              ]),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _demo(String label, String email) => ActionChip(
        backgroundColor: Colors.white,
        side: BorderSide.none,
        label: Text(label, style: tx(12.5, w: FontWeight.w600)),
        onPressed: () => setState(() {
          _email.text = email;
          _pass.text = '123456';
        }),
      );
}

class _Hero extends StatelessWidget {
  const _Hero();
  Widget _feature(IconData i, String t) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(12)),
            child: Icon(i, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(t, style: tx(15, w: FontWeight.w500, color: Colors.white))),
        ]),
      );

  Widget _tile(String e, double angle) => Transform.rotate(
        angle: angle,
        child: Container(
          width: 92,
          height: 92,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(26)),
          child: Text(e, style: const TextStyle(fontSize: 46)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFFF06A3C), Color(0xFFC63F1A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Stack(children: [
        Positioned(right: -80, top: -80, child: Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.08)))),
        Positioned(left: -100, bottom: -100, child: Container(width: 340, height: 340, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.07)))),
        Padding(
          padding: const EdgeInsets.all(56),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Logo(light: true, size: 24),
            const Spacer(),
            Row(children: [_tile('🍜', -0.12), const SizedBox(width: 16), _tile('🥗', 0.08), const SizedBox(width: 16), _tile('🍮', -0.06)]),
            const SizedBox(height: 36),
            Text('Học nấu ăn thông minh,\ntừng bước dễ dàng.', style: hd(40, color: Colors.white)),
            const SizedBox(height: 14),
            Text('Công thức rõ ràng, video hướng dẫn và AI gợi ý món từ nguyên liệu có sẵn trong bếp của bạn.',
                style: tx(16, color: Colors.white.withOpacity(0.9), height: 1.55)),
            const SizedBox(height: 32),
            _feature(Icons.play_circle_outline_rounded, 'Video hướng dẫn cho từng món'),
            _feature(Icons.format_list_numbered_rounded, 'Các bước chế biến kèm hình minh họa'),
            _feature(Icons.auto_awesome_rounded, 'AI nhận diện nguyên liệu & gợi ý món'),
            _feature(Icons.calendar_month_rounded, 'Lên thực đơn theo ngày hoặc tuần'),
            const Spacer(),
          ]),
        ),
      ]),
    );
  }
}
